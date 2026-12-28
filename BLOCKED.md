# Blokováno / čeká na člověka

| Datum | Čeho se týká | Co je blokované | Co by pomohlo |
|---|---|---|---|
| 2026-12-28 | rešerše (všechny problémy) | Google Scholar vrací z tohoto prostředí HTTP 403. Rešerše proto běží přes arXiv, erdosproblems.com a webové vyhledávání. | ruční kontrola na Scholaru |
| 2026-12-28 | #588, #101, #634 (a další Lean tvrzení) | Nezávislé přestavění Lean důkazů. Session nesmí číst cizí GitHub repozitáře (připojení `tokengr1nder/Erdos588` zamítnuto) a `github.com` vrací přes proxy 403, takže nejde stáhnout ani Mathlib. Týká se i `mjbeeson/TriangleTilingPrimeLean` (#634). | Člověk spustí `lake build` na commitech uvedených v results/*.md, nebo povolí přístup k repozitářům. |
| 2026-12-28 | #99, #634 | Obsah repozitářů, které zmiňují jen výsledky vyhledávání, jsem nečetl (cizí GitHub): `lean4human/L4H-20261216-…-DiameterMinimizersContainUnitEquilateralTriangles` (#99), `ElVec1o/erdos634_primes_and_N200`, `maddog107/erdos-634-n284` (#634). | Člověk zkontroluje, jestli obsahují důkaz, nebo jen zadání. |
| 2026-12-28 | #1052 | CP-SAT kontrolu bez lemmatu jsem nespustil pro B ≥ 10^8 (odhad 13–20 GiB RAM podle [EPAD]). Výsledek pro 10^8–10^10 proto stojí na lemmatu o dosažitelnosti (textový důkaz). | Lidská kontrola lemmatu v results/1052.md, nebo stroj s více RAM. |
