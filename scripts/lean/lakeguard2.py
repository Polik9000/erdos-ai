#!/usr/bin/env python3
"""Parallel `lake build` under a free-memory watchdog, with serial passes.

usage: lakeguard.py <project_dir> <min_free_gb> <target> [<target> ...]

Round loop:
1. Run `lake build <targets>` (Lake's own parallelism). A watchdog reads
   MemAvailable from /proc/meminfo every second; if it drops below
   <min_free_gb>, it kills every descendant process. (Summing RSS would
   count the memory-mapped Mathlib .olean files once per process.)
2. If that build was killed, list the modules that are ready to build
   (`lake build --no-build` names stale modules whose dependencies are
   up to date), build each of them alone, then go back to step 1.
3. If the parallel build failed on its own (the kernel OOM killer stopped a
   `lean` process: "Lean exited with code 137"), build each module that
   failed alone, then go back to step 1. Any other failure stops the loop.
Lake is incremental, so a killed build loses only the modules in flight.
"""
import os
import subprocess
import sys
import threading
import time

proj, min_free, targets = sys.argv[1], float(sys.argv[2]), sys.argv[3:]


def log(msg):
    sys.stderr.write(f"[lakeguard {time.strftime('%H:%M:%S')}] {msg}\n")
    sys.stderr.flush()


def mem_available_gb():
    with open("/proc/meminfo") as f:
        for ln in f:
            if ln.startswith("MemAvailable:"):
                return int(ln.split()[1]) / 1048576
    return float("inf")


def descendants():
    out = subprocess.run(["ps", "-axo", "pid=,ppid="], capture_output=True, text=True).stdout
    kids = {}
    for ln in out.splitlines():
        p = ln.split()
        if len(p) == 2:
            kids.setdefault(int(p[1]), []).append(int(p[0]))
    stack, res = [os.getpid()], []
    while stack:
        for pid in kids.get(stack.pop(), []):
            res.append(pid)
            stack.append(pid)
    return res


def guarded(cmd):
    """Run cmd; kill it if free memory falls below the limit. Returns (rc, killed, lowest_free)."""
    killed = threading.Event()
    stop = threading.Event()
    low = [float("inf")]

    def watch():
        while not stop.is_set():
            time.sleep(1)
            free = mem_available_gb()
            low[0] = min(low[0], free)
            if free < min_free:
                killed.set()
                for pid in descendants():
                    try:
                        os.kill(pid, 9)
                    except OSError:
                        pass
                return

    th = threading.Thread(target=watch, daemon=True)
    th.start()
    p = subprocess.Popen(cmd, cwd=proj, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
    out = []
    for ln in p.stdout:
        sys.stdout.write(ln); sys.stdout.flush()
        out.append(ln)
    rc = p.wait()
    stop.set()
    th.join(timeout=5)
    guarded.last_output = out
    return rc, killed.is_set(), low[0]


def ready_modules():
    r = subprocess.run(["lake", "build", "--no-build"] + targets, cwd=proj, capture_output=True, text=True)
    if r.returncode == 0:
        return []
    mods, grab = [], False
    for ln in (r.stdout + "\n" + r.stderr).splitlines():
        if ln.startswith("Some required targets logged failures"):
            grab = True
            continue
        if grab:
            if ln.startswith("- "):
                mods.append(ln[2:].strip())
            elif ln.strip():
                grab = False
    return [m for m in mods if m]


t0 = time.time()
for rnd in range(1, 200):
    log(f"round {rnd}: parallel lake build ({time.time() - t0:.0f}s elapsed)")
    rc, killed, low = guarded(["lake", "build"] + targets)
    log(f"round {rnd}: parallel rc={rc} killed={killed} lowest MemAvailable {low:.1f} GB")
    if rc == 0 and not killed:
        log(f"done after {time.time() - t0:.0f}s")
        sys.exit(0)
    if not killed:
        out = guarded.last_output
        failed, oom_only = [], True
        for i, ln in enumerate(out):
            if ln.startswith("✖ ") and " Building " in ln:
                mod = ln.split(" Building ", 1)[1].split(" (")[0].strip()
                nxt = "".join(out[i + 1:i + 4])
                if "exited with code 137" not in nxt:
                    oom_only = False
                failed.append(mod)
        if not failed or not oom_only:
            log(f"parallel build failed (not only OOM kills; failed={failed}): stopping")
            sys.exit(rc or 1)
        log(f"round {rnd}: OOM-killed modules, building them alone: {failed}")
        for m in failed:
            rc2, killed2, low2 = guarded(["lake", "build", m])
            log(f"round {rnd}: serial {m} rc={rc2} killed={killed2} lowest {low2:.1f} GB")
            if rc2 != 0:
                log("serial build failed: stopping")
                sys.exit(rc2 or 1)
        continue
    mods = ready_modules()
    if not mods:
        log("killed, but no ready module listed: stopping")
        sys.exit(3)
    for m in mods:
        log(f"round {rnd}: serial build of {m}")
        rc, killed, low = guarded(["lake", "build", m])
        if rc != 0:
            log(f"serial build of {m} failed rc={rc} killed={killed} lowest {low:.1f} GB: stopping")
            sys.exit(rc or 1)
log("too many rounds")
sys.exit(4)
