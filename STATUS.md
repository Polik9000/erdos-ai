# Stav

Stavy: `zkoušeno` (bez výsledku), `částečně` (vyřešena jen část zadání), `výsledek` (zdroj řešení / ověřený protipříklad / kontrolovaný důkaz).

| Problém | Stav | Výsledek | Odkaz |
|---|---|---|---|
| [#588](https://www.erdosproblems.com/588) | výsledek | zdroj řešení: Lean důkaz třetí strany (Palomar 2026-12-18); mnou přestavěn, Comparator OK (jádra Lean + nanoda) | [results/588.md](results/588.md) |
| [#1052](https://www.erdosproblems.com/1052) | zkoušeno (5/5) | otevřený; dílčí výpočet: šesté UPN má složku > 10^11 (dvě metody do 10^7, dvě implementace do 10^10, lemma ověřené v Lean); cizí práce: jen Lean varianty v₂≤2, v₂≤6 | [results/1052.md](results/1052.md) |
| [#634](https://www.erdosproblems.com/634) | částečně (literatura) | prvočísla vyřešena (19 nejde): Beeson–Roşu arXiv:2607.23453 v4, Lean důkaz mnou postaven (2026-12-28), axiomy standardní; složená n otevřená | [results/634.md](results/634.md) |
| [#99](https://www.erdosproblems.com/99) | zkoušeno | otevřený; **ověřeno cizí dílčí řešení** (Lean, Stewart: konečně mnoho optim ⇒ ano; mnou postaveno, Comparator OK, jádra Lean + nanoda); numerika n≤40 bez protipříkladu | [results/99.md](results/99.md) |
| [#101](https://www.erdosproblems.com/101) | výsledek | zdroj řešení: případ k=4 Lean důkazu #588 (znění z FC mnou odvozeno v Lean) + Lean důkaz Epoch (nestavěn) | [results/101.md](results/101.md) |
| [#159](https://www.erdosproblems.com/159) | zkoušeno (4 pokusy) | otevřený (DS1.18 04/2026: důkaz není znám); **nikdo nic nemá** (kontrola 2026-12-28); polaritní grafy q≤13: α≈0.8·N^{3/4}, protipříklad nejsou | [results/159.md](results/159.md) |
| [#1055](https://www.erdosproblems.com/1055) | zkoušeno (3 pokusy) | otevřený; **nikdo nic nemá**; dílčí: Lean důkaz FC varianty `exists_p` (každá třída je neprázdná; Comparator OK, jádra Lean + nanoda); třídy všech prvočísel do 4·10^9 pro p±1, shoda s A005113 a(1..14) a A056637 a(1..15) | [results/1055.md](results/1055.md) |
| [#693](https://www.erdosproblems.com/693) | zkoušeno (2 pokusy) | otevřený; **nikdo nic nemá**; max. mezery pro k=2 (n≤3000 všechna, vybraná do 1.28·10^5), k=3..5; vždy ≤1.73(log n)^2, bez protipříkladu; shoda s A391118 (n≤1000) a s hrubou silou | [results/693.md](results/693.md) |
| [#1073](https://www.erdosproblems.com/1073) | zkoušeno (2 pokusy) | otevřený; **nikdo nic nemá** (OEIS jen heuristika); všechna u<10^11: A(10^11)=11602, A(x)≈24·√x/log²x pro 10^5≤x≤10^11 (data ukazují na odpověď „ne“, bez důkazu); shoda s b-filem A256519, hrubou silou do 3·10^7 a přímou kontrolou každého u | [results/1073.md](results/1073.md) |
| [#1203](https://www.erdosproblems.com/1203) | **dílčí: Lean důkaz varianty** | otevřený (F(n)→∞); **nikdo nic nemá**; dokázal jsem FC `erdos_1203.variants.lower_bound` (F(n) ≥ 1−ε, ve FC `sorry`), Comparator OK pro HEAD i pro znění z FC PR #8571 | [results/1203.md](results/1203.md) |

## Kde nikdo nic nemá (kontrola 2026-12-28)

Prošel jsem Formal Conjectures (HEAD `017f9f7`), celý registr Palomar (4677 záznamů do 25. 12. 2026), arXiv a stránky problémů a fóra.

| Problém | Cizí řešení nebo rozpracování |
|---|---|
| #159 | **nikdo nic nemá**: FC `research open`, Palomar nic, arXiv nic nového, 0 komentářů, 0 proof claims |
| #1055 | **nikdo nic nemá**: FC `research open` (varianta `exists_p` `textbook` bez důkazu, teď dokázána zde), Palomar nic, arXiv nic, 0 komentářů, 0 proof claims |
| #693 | **nikdo nic nemá**: FC `research open`, Palomar nic, arXiv jen práce o hustotě (Ford 2008, Ford–Gabdullin–Pratt 2026, Haddad), 0 komentářů, 0 proof claims |
| #1073 | **nikdo nic nemá**: FC `research open`, Palomar nic, arXiv nic, 0 komentářů; OEIS A256519 má jen heuristickou domněnku (Singh, 12/2026) |
| #1203 | **nikdo nic nemá**: FC hlavní `research open`, `lower_bound` `research solved` se `sorry`; PR #8571 jen mění znění; Palomar nic, arXiv nic |
| #1052 | celý problém nikdo. Jen Lean varianty $v_2\le2$ a $v_2\le6$ (Palomar), arXiv:2605.20475 (redukce) |
| #99 | celý problém nikdo. Dílčí Lean výsledek (Palomar 2026-10-16-000010, Stewart): konečně mnoho optim ⇒ ano, ověřen comparatorem |
| #634 | prvočísla: Beeson–Roşu + Lean. Složená n: dva neověřené repozitáře (ElVec1o, maddog107), viz results/634.md |
| #588, #101 | vyřešeno (Lean, Palomar) |

Další problémy, u kterých nikdo nic nemá: [NEXT.md](NEXT.md).
