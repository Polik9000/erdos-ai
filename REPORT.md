# Report z bezobslužného běhu (2026-12-28)

> Nic z tohoto repa není ověřený důkaz, dokud to nepotvrdí Lean nebo člověk.
> Kde píšu „Lean důkaz", jde o důkaz třetí strany. Důkaz #588 (a z něj #101) jsem 2026-12-28 sám přestavěl a zkontroloval nástrojem `lake comparator`. Ostatní jsem nestavěl.

## Metrika

**Problémy s výsledkem: 2 ze 6** (oba „nalezen zdroj řešení").
Navíc 1 problém je částečně vyřešený v literatuře (#634, prvočíselný případ).
Ověřený protipříklad: 0. Vlastní důkaz s kontrolovanými kroky: 0.

| Problém | Stav | Výsledek | Typ výsledku |
|---|---|---|---|
| [#588](results/588.md) | výsledek | kladně pro každé $k\ge4$: Lean důkaz (PALOMAR-2026-12-18-000143), mnou přestavěn, Comparator OK | zdroj řešení (Lean, třetí strana, ověřeno) |
| [#101](results/101.md) | výsledek | případ $k=4$ důkazu #588, znění z Formal Conjectures odvozeno v Lean; také Lean důkaz Epoch Research | zdroj řešení (Lean, třetí strana, ověřeno) |
| [#634](results/634.md) | částečně | prvočísla vyřešena: $p$ jde ⇔ $p=2,3$ nebo $p\equiv1\pmod 4$; **19 nejde** (Beeson–Roşu, arXiv:2607.23453 v4, Lean podle autorů). Složená $n$ otevřená | zdroj řešení podotázky |
| [#1052](results/1052.md) | zkoušeno | otevřené. Vlastní výpočet: šesté UPN má prvomocninnou složku $>10^{10}$ | dílčí výpočet |
| [#99](results/99.md) | zkoušeno | otevřené. Lean dílčí výsledek (Stewart): konečně mnoho optim ⇒ ano. Numerika $n\le40$: od $n\ge10$ vždy jednotkový trojúhelník | dílčí literatura + numerika |
| [#159](results/159.md) | zkoušeno | otevřené (Radziszowski DS1.18, 04/2026: „no such proof is known") | — |

Všech šest problémů je zkoušeno. Na žádný jsem nepotřeboval všech 5 pokusů. U #159 a #99 další pokus nedává smysl, protože asymptotické tvrzení konečný výpočet nerozhodne. Končím proto podle pravidla o stagnaci.

## Co je nové oproti tomu, co jsem našel

1. **#1052:** úplné prohledávání „boxu složek" nezávislou metodou (DFS od semene $2^a+1$). Úplnost se opírá o krátké lemma o dosažitelnosti (textový důkaz v results/1052.md, **návrh, čeká na člověka**).
   Do $B=10^7$ souhlasí s vlastní implementací CP-SAT modelu bez lemmatu a s publikovaným výpočtem na erdosproblemaday.com. Rozšířeno na $B=10^{10}$ (918 mil. uzlů, 43 min).
   Vedlejší nález: v arXiv:2605.20475 (Prop. 1) je chybný krok $p-1\mid p^e+1$. Přepočítáno, totéž hlásí erdosproblemaday.com.
2. **#99:** numerické optimum pro $n\le40$ reprodukuje všechna mně známá přesná $D(n)$ ($n=4..13$) na 9 číslic včetně počtu jednotkových trojúhelníků (10, 12, 13). Bez jednotkového trojúhelníku vyšla jen $n=4,5,6,8,9$.
3. **#634:** přesnou aritmetikou jsem zkontroloval tabulku 4 z Beeson–Roşu (square-free rozřezání 143, 330, 4830): úhly i poměr ploch sedí.
4. **#159:** erdosproblems.com uvádí slabší dolní mez (Spencer 1977) než DS1 (Bohman–Keevash 2010, $\Omega(n^{3/2}/\log n)$).
5. **Stav v `data/problems.yaml` zaostává:** #101 tam má `open / unformalized` (2025-08-31), přestože existují Lean důkazy z prosince 2026.

Nic z toho jsem nikam nehlásil ani nepublikoval (pravidlo 1).

## Ověřování

| Tvrzení | Jak ověřeno |
|---|---|
| 5 známých UPN splňuje definici | `scripts/1052/upn_verify.py`: přímo z definice (všichni dělitelé, $\gcd(d,n/d)=1$) |
| žádné jiné UPN $\le10^6$ | tamtéž, sken z definice |
| žádné jiné UPN s komponentami $\le10^7$ | dvě nezávislé metody (DFS, CP-SAT) |
| žádné jiné UPN s komponentami $\le10^{10}$ | DFS (podmíněno lemmatem) |
| numerické konfigurace #99 | `scripts/99/check_config.py` (čistý Python, nezávislý na optimalizátoru) |
| tabulka 4 Beeson–Roşu | `scripts/634/check_tables.py` (celá čísla, Heron) |
| formální zadání #588 = slovní zadání | ruční rozbor Lean definic (results/588.md §3), AI, ne člověk |
| `Challenge.lean` #588 = Formal Conjectures | `scripts/588/compare_statement.py` (doslovná shoda 5 deklarací) |
| Lean důkaz #588 dokazuje `Challenge` | `lake build` (0 chyb), `#print axioms` (jen standardní), `lake comparator` v sandboxu proti čistému exportu zadání, jádra Lean + nanoda (results/588.md §5) |
| #101 (znění FC) plyne z #588 | `scripts/101/Erdos101FromFC.lean`, standardní axiomy |

## Co čeká na člověka (podrobně v [BLOCKED.md](BLOCKED.md))

1. Lean důkaz #588/#101 je přestavěný a zkontrolovaný (2026-12-28). Člověk by měl ještě přečíst formální zadání a potvrdit, že odpovídá otázce. Build #634 (`mjbeeson/TriangleTilingPrimeLean` v1.0) běží.
2. Zkontrolovat lemma o dosažitelnosti v results/1052.md (na něm stojí výsledek pro $B>10^7$).
3. Google Scholar nebyl dostupný (403). Rešerše šla přes arXiv, Crossref, erdosproblems.com, registr Palomar a webové vyhledávání.
4. `.github/workflows/lean.yml` je připravený jen na ruční spuštění a nespouštěl jsem ho. Repo zatím nemá `lakefile` ani `lean-toolchain`.

## Struktura výstupů

- `results/<číslo>.md`: co jsem zkoušel, co vyšlo, odkazy
- `results/data/<číslo>/`: logy a data výpočtů
- `scripts/<číslo>/`: kód (Python 3; #1052 CP-SAT a #99 potřebují `ortools`, resp. `numpy`/`scipy`)
- `STATUS.md`: přehledová tabulka
