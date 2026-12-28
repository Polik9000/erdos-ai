# Report z bezobslužného běhu (2026-12-28, kolo 2)

> Nic z tohoto repa není ověřený důkaz, dokud to nepotvrdí Lean nebo člověk.
> Kde píšu „Lean důkaz", jde o důkaz třetí strany, pokud neuvádím jinak. Cizí Lean důkazy k #588 (a z něj #101) a dílčí výsledek k #99 jsem sám postavil a zkontroloval nástrojem `lake comparator`. Lean důkaz prvočíselného případu #634 jsem postavil a zkontroloval jeho axiomy.
> Vlastní Lean soubory jsou dva: odvození #101 z #588 a lemma o dosažitelnosti u #1052.

## Metrika

**Problémy s výsledkem: 2 ze 6** (#588, #101: nalezen zdroj řešení, ověřeno Leanem a comparatorem).
Navíc 2 problémy mají ověřený dílčí výsledek:
- #634: prvočíselný případ, Lean postaven, axiomy standardní;
- #99: Stewartova implikace, Comparator OK.
Ověřený protipříklad: 0. Vlastní důkaz s kontrolovanými kroky: 0 celých problémů. Mám jedno pomocné lemma v Lean (#1052).

| Problém | Stav | Výsledek | Typ výsledku | Pokusy |
|---|---|---|---|---|
| [#588](results/588.md) | výsledek | kladně pro každé $k\ge4$: Lean důkaz (PALOMAR-2026-12-18-000143), mnou přestavěn, Comparator OK | ověřeno cizí řešení (Lean) | — |
| [#101](results/101.md) | výsledek | případ $k=4$ důkazu #588, znění z Formal Conjectures odvozeno v Lean | ověřeno cizí řešení (Lean) | — |
| [#634](results/634.md) | částečně | prvočísla: $p$ jde ⇔ $p=2,3$ nebo $p\equiv1\pmod 4$; **19 nejde** (Beeson–Roşu v4). Jejich Lean důkaz jsem postavil (1180 modulů), `prime634cor` má jen standardní axiomy. Složená $n$ otevřená. Dva cizí repozitáře se složenými $n$ jsou neověřené. | zdroj řešení podotázky (Lean postaven) | jen build (podle zadání) |
| [#1052](results/1052.md) | zkoušeno | otevřené. Šesté UPN, pokud existuje, má prvomocninnou složku $>10^{11}$. Lemma, na kterém hledání stojí, je v Lean. | dílčí výpočet | 5/5 |
| [#99](results/99.md) | zkoušeno | otevřené. **Ověřeno cizí dílčí řešení:** Lean výsledek Stewarta (Palomar), konečně mnoho optim ⇒ ano. Mnou postaven, Comparator OK (jádra Lean + nanoda). Numerika $n\le40$. | ověřené cizí dílčí řešení + numerika | 3 |
| [#159](results/159.md) | zkoušeno | otevřené, **nikdo nic nemá**. Polaritní grafy ($q\le13$) mají $\alpha\approx0.8N^{3/4}$, takže protipříklad nejsou. | — | 4 |

## Kolo 2 (2026-12-28): co přibylo

1. **Rešerše pro #99, #159, #1052**: Formal Conjectures na HEAD `017f9f7` (28. 12. 2026), celý registr Palomar (4677 záznamů do 25. 12. 2026), dvě dávky dotazů na arXiv API, stránky problémů a fórum.
   - Nový skript [scripts/registry/palomar_erdos_index.py](scripts/registry/palomar_erdos_index.py) indexuje záznamy Palomaru podle čísla problému.
   - Index: [results/data/registry/](results/data/registry/), 904 odkazů, 560 problémů.
   - Výsledky arXiv: [results/data/lit/arxiv_2026-12-28.md](results/data/lit/arxiv_2026-12-28.md).
   - Řešení žádného z těchto tří problémů jsem nenašel. Tabulka „kde nikdo nic nemá" je v [STATUS.md](STATUS.md).
2. **#1052**:
   - Aritmetické jádro lemmatu o dosažitelnosti je dokázané v Lean ([scripts/1052/ReachLemma.lean](scripts/1052/ReachLemma.lean)), jen se standardními axiomy.
   - Hledání jsem přepsal do C. Pro $10^8$, $10^9$ a $10^{10}$ dává přesně stejné stromy jako Python (počet uzlů pro každé $a$).
   - Rozšířil jsem ho na $10^{11}$: 10 mld. uzlů, 26 min, nic nového.
3. **#159**: přesná nezávislost polaritních grafů $ER_q$ pro $q\le11$ (CP-SAT) a meze pro $q=13$. Data potvrdil nezávislý skript v čistém Pythonu.
4. **NEXT.md**: 6 dalších problémů (#1055, #1073, #693, #463, #1203, #680), které jsou otevřené, formalizované, bez diskuse a bez záznamu v Palomaru. Kandidáty vybral skript [scripts/registry/select_next.py](scripts/registry/select_next.py), pak jsem je zkontroloval ručně.
5. **#634**: build Lean knihovny Beeson–Roşu (`mjbeeson/TriangleTilingPrimeLean`, Lean 4.30.0, cílová knihovna `TriangleTilingLaczkovich` asi s 1180 vlastními moduly).
   - Na 4 jádrech a 16 GB RAM některé moduly potřebují víc paměti, než stroj dá při paralelním buildu. Jádro je zabíjí (exit 137).
   - Postup: paralelní build, zabité moduly se pak staví samostatně ([scripts/lean/lakeguard2.py](scripts/lean/lakeguard2.py)).
   - Výsledek: build dokončen. `TriangleTiling.Prime.prime634cor` má jen `[propext, Classical.choice, Quot.sound]`.
   - Comparator nejde (Lean 4.30.0, projekt nemá `comparator.json`). Podle zadání jsem na #634 nic dalšího nedělal.
6. **#99**: Stewartův Lean dílčí výsledek jsem ověřil stejně jako #588.
   - Postup: build, `#print axioms`, čistý export zadání se stejným seznamem deklarací, jaký exportuje comparator, a `lake comparator` v sandboxu.
   - Výsledek: „Your solution is okay!", jádra Lean i nanoda.
   - Zapsáno jako **ověřeno cizí dílčí řešení**, ne jako vlastní výsledek.

## Kolo 1: co je nové oproti tomu, co jsem našel

1. **#1052:** úplné prohledávání „boxu složek" vlastní metodou (DFS od semene $2^a+1$). Do $B=10^7$ souhlasí s vlastním CP-SAT modelem bez lemmatu.
   Vedlejší nález: v arXiv:2605.20475 (Prop. 1) je chybný krok $p-1\mid p^e+1$. Totéž hlásí erdosproblemaday.com.
2. **#99:** numerické optimum pro $n\le40$ reprodukuje všechna mně známá přesná $D(n)$ ($n=4..13$) na 9 číslic, včetně počtu jednotkových trojúhelníků (10, 12, 13).
3. **#634:** přesnou aritmetikou jsem zkontroloval tabulku 4 z Beeson–Roşu (square-free rozřezání 143, 330, 4830).
4. **#159:** erdosproblems.com uvádí slabší dolní mez (Spencer 1977) než DS1 (Bohman–Keevash 2010).
5. **Stav v `data/problems.yaml` zaostává:** #101 tam má `open / unformalized`, přestože existují Lean důkazy z prosince 2026.

Nic z toho jsem nikam nehlásil ani nepublikoval (pravidlo 1).

## Ověřování

| Tvrzení | Jak ověřeno |
|---|---|
| 5 známých UPN splňuje definici | `scripts/1052/upn_verify.py`: přímo z definice |
| žádné jiné UPN $\le10^6$ | tamtéž, sken z definice |
| žádné jiné UPN s komponentami $\le10^7$ | dvě nezávislé metody (DFS, CP-SAT) |
| žádné jiné UPN s komponentami $\le10^{10}$ | DFS ve dvou implementacích (Python, C) se shodnými stromy; podmíněno lemmatem |
| žádné jiné UPN s komponentami $\le10^{11}$ | DFS v C; podmíněno lemmatem a implementací |
| jádro lemmatu o dosažitelnosti (#1052) | Lean 4.35.0-rc2 + Mathlib, `#print axioms`: jen standardní |
| $\alpha(ER_q)$ pro $q\le13$ (#159) | CP-SAT; `scripts/159/check_polarity.py` (bez C4, nezávislost, hrubá síla pro $N\le60$) |
| numerické konfigurace #99 | `scripts/99/check_config.py` (čistý Python) |
| tabulka 4 Beeson–Roşu | `scripts/634/check_tables.py` (celá čísla, Heron) |
| `Challenge.lean` #588 = Formal Conjectures | `scripts/588/compare_statement.py` (doslovná shoda 5 deklarací) |
| Lean důkaz #588 dokazuje `Challenge` | `lake build`, `#print axioms`, `lake comparator` v sandboxu, jádra Lean + nanoda |
| #101 (znění FC) plyne z #588 | `scripts/101/Erdos101FromFC.lean`, standardní axiomy |
| prvočíselný případ #634 (Beeson–Roşu) | `lake build TriangleTilingLaczkovich` (Lean 4.30.0), `scripts/634/Ax634.lean`: standardní axiomy; bez comparatoru |
| dílčí výsledek #99 (Stewart) | `lake build`, `scripts/99/Ax99.lean` (standardní axiomy), `lake comparator` proti čistému exportu zadání, jádra Lean + nanoda |

## Co čeká na člověka (podrobně v [BLOCKED.md](BLOCKED.md))

1. Přečíst formální zadání #588/#101, #634 (`CongruentDissection`) a #99 (Stewart) a potvrdit, že odpovídají otázkám. Kontrola v repu je strojová a AI, ne lidská.
2. Spojovací krok lemmatu u #1052 (že množina nedosažených složek splňuje předpoklad Lean věty) je textový.
3. Google Scholar nebyl dostupný (403).
4. `.github/workflows/lean.yml` je připravený jen na ruční spuštění a nespouštěl jsem ho.

## Struktura výstupů

- `results/<číslo>.md`: co jsem zkoušel, co vyšlo, odkazy
- `results/data/<číslo>/`: logy a data výpočtů
- `scripts/<číslo>/`: kód (Python 3, C; CP-SAT potřebuje `ortools`)
- `scripts/registry/`: index registru Palomar a výběr do NEXT.md
- `STATUS.md`: přehledová tabulka a „kde nikdo nic nemá"
- `NEXT.md`: dalších 6 problémů
