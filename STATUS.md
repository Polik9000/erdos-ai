# Stav

Stavy: `zkoušeno` (bez výsledku), `částečně` (vyřešena jen část zadání), `výsledek` (zdroj řešení / ověřený protipříklad / kontrolovaný důkaz).

| Problém | Stav | Výsledek | Odkaz |
|---|---|---|---|
| [#588](https://www.erdosproblems.com/588) | výsledek | zdroj řešení: Lean důkaz třetí strany (Palomar 2026-12-18); mnou přestavěn, Comparator OK (jádra Lean + nanoda) | [results/588.md](results/588.md) |
| [#1052](https://www.erdosproblems.com/1052) | zkoušeno (5/5) | otevřený; dílčí výpočet: šesté UPN má složku > 10^11 (dvě metody do 10^7, dvě implementace do 10^10, lemma ověřené v Lean); cizí práce: jen Lean varianty v₂≤2, v₂≤6 | [results/1052.md](results/1052.md) |
| [#634](https://www.erdosproblems.com/634) | částečně (literatura) | prvočísla vyřešena (19 nejde): Beeson–Roşu arXiv:2607.23453 v4, Lean důkaz mnou postaven (2026-12-28), axiomy standardní; složená n otevřená | [results/634.md](results/634.md) |
| [#99](https://www.erdosproblems.com/99) | zkoušeno | otevřený; **ověřeno cizí dílčí řešení** (Lean, Stewart: konečně mnoho optim ⇒ ano; mnou postaveno, Comparator OK, jádra Lean + nanoda); numerika n≤40 bez protipříkladu; hodnoty n=9..13 souhlasí s počítačovými důkazy na aiXiv (hanchu 2612.01889: D₉ s 0 jedn. trojúhelníky, Jeong 2612.03699) | [results/99.md](results/99.md) |
| [#101](https://www.erdosproblems.com/101) | výsledek | zdroj řešení: případ k=4 Lean důkazu #588 (znění z FC mnou odvozeno v Lean) + Lean důkaz Epoch (nestavěn) | [results/101.md](results/101.md) |
| [#159](https://www.erdosproblems.com/159) | zkoušeno (4 pokusy) | otevřený (DS1.18 04/2026: důkaz není znám); **nikdo nic nemá** (kontrola 2026-12-28); polaritní grafy q≤13: α≈0.8·N^{3/4}, protipříklad nejsou | [results/159.md](results/159.md) |
| [#1055](https://www.erdosproblems.com/1055) | zkoušeno (3 pokusy) + **ověřeno cizí řešení** varianty | otevřený; k hlavním otázkám nikdo nic nemá; dílčí: Lean důkaz FC varianty `exists_p` (každá třída je neprázdná; Comparator OK). **Starší cizí důkazy téže varianty** (FC PR #11225, rolottr; earakely-scale/erdos přes FC PR #8909) jsem ověřil comparatorem. Třídy všech prvočísel do 4·10^9 pro p±1, shoda s A005113 a(1..14) a A056637 a(1..15) | [results/1055.md](results/1055.md) |
| [#693](https://www.erdosproblems.com/693) | zkoušeno (2 pokusy) | otevřený; **nikdo nic nemá**; max. mezery pro k=2 (n≤3000 všechna, vybraná do 1.28·10^5), k=3..5; vždy ≤1.73(log n)^2, bez protipříkladu; shoda s A391118 (n≤1000) a s hrubou silou | [results/693.md](results/693.md) |
| [#1073](https://www.erdosproblems.com/1073) | zkoušeno (2 pokusy) + **ověřeno cizí řešení** dílčího odhadu | otevřený. Rozpracování: Jain (aiXiv 2612.04324, data do 10^12, A(x) ≪ x/√(log x loglog x)), FC PR #10801 + Lean důkaz A(x) ≪ x/log x (nulltakt, Comparator OK). Vlastní data: všechna u<10^11, A(10^11)=11602, A(x)≈24·√x/log²x, shoda s b-filem A256519, Jainovým seznamem, hrubou silou a přímou kontrolou | [results/1073.md](results/1073.md) |
| [#1203](https://www.erdosproblems.com/1203) | **dílčí: Lean důkaz varianty** | otevřený (F(n)→∞); formálně nikdo nic (textové preprinty na aiXiv, viz results); dokázal jsem FC `erdos_1203.variants.lower_bound` (F(n) ≥ 1−ε, ve FC `sorry`), Comparator OK pro HEAD i pro znění z FC PR #8571 | [results/1203.md](results/1203.md) |
| [#463](https://www.erdosproblems.com/463) | zkoušeno (2 pokusy) | otevřený; FC/Palomar/arXiv nic, na aiXiv textový důkaz verze „pro skoro všechna n“ (Tong 2612.00107); G(n), s(n) pro všechna n ≤ 10^10: G(n)=0 naposledy n=19380, min G/√n na dyadických intervalech roste k 0.79, max s/√n → 1; shoda s hrubou silou (n ≤ 10^5), A401176 a bodovými kontrolami | [results/463.md](results/463.md) |
| [#680](https://www.erdosproblems.com/680) | zkoušeno (2 pokusy) | otevřený; **nikdo nic nemá**; pro 116 ≤ n ≤ 10^10 vždy existuje k ≤ 234 s p(n+k) > k²+1 (výjimky jen 3, 7, 13, 23, 31, 113, 115); c*(n) = max log p(n+k)/√k ≥ 1.279 pro 10^4 ≤ n ≤ 10^10; obě části se redukují na otázky o mezerách mezi prvočísly | [results/680.md](results/680.md) |

## Kde nikdo nic nemá (kontrola 2026-12-28)

Prošel jsem Formal Conjectures (HEAD `017f9f7`), celý registr Palomar (4677 záznamů do 25. 12. 2026), arXiv a stránky problémů a fóra.

| Problém | Cizí řešení nebo rozpracování |
|---|---|
| #159 | **nikdo nic nemá**: FC `research open`, Palomar nic, arXiv nic nového, 0 komentářů, 0 proof claims. Dodatečně aiXiv: jen nová dolní mez (Quintero 2612.08277); FC PR #11755 přidává známé meze se `sorry` |
| #1055 | k hlavním otázkám **nikdo nic nemá**: FC `research open`, Palomar nic, arXiv nic, 0 komentářů. Varianta `exists_p` (`textbook`) má na HEAD `sorry`, ale v otevřených FC PR #11225 a #8909 jsou dva cizí důkazy (ověřeno, opraveno 28. 12. večer) |
| #693 | **nikdo nic nemá**: FC `research open`, Palomar nic, arXiv jen práce o hustotě (Ford 2008, Ford–Gabdullin–Pratt 2026, Haddad), 0 komentářů, 0 proof claims |
| #1073 | ~~nikdo nic nemá~~ **opraveno 28. 12. večer:** FC HEAD, Palomar a arXiv nic, ale existuje preprint Jain (aiXiv 2612.04324) a FC PR #10801 s Lean důkazem A(x) ≪ x/log x (nulltakt). Hlavní otázka otevřená |
| #1203 | hlavní otázku nikdo nemá: FC `research open`, `lower_bound` `research solved` se `sorry`, PR #8571 jen mění znění, Palomar nic, arXiv nic. Na aiXiv jsou textové preprinty (Yi Yu 2612.00916/00268: verze „skoro všude“ a F(n)>1; Hong 2612.09448), bez Lean |
| #463 | FC `research open`, Palomar nic, arXiv nic, 0 komentářů; aiXiv: textový preprint pro skoro všechna n (bez Lean) |
| #680 | **nikdo nic nemá**: FC `research open` (obě části), Palomar nic, arXiv nic, aiXiv nic, 0 komentářů |
| #1052 | celý problém nikdo. Jen Lean varianty $v_2\le2$ a $v_2\le6$ (Palomar), arXiv:2605.20475 (redukce); aiXiv Yi Yu 2612.00212 (textová dílčí klasifikace, bez Lean) |
| #99 | celý problém nikdo. Dílčí Lean výsledek (Palomar 2026-10-16-000010, Stewart): konečně mnoho optim ⇒ ano, ověřen comparatorem |
| #634 | prvočísla: Beeson–Roşu + Lean. Složená n: dva neověřené repozitáře (ElVec1o, maddog107), viz results/634.md. aiXiv Bonfioli 2609.02972 (starší než v4, závěr nemění) |
| #588, #101 | vyřešeno (Lean, Palomar) |

Další problémy, u kterých nikdo nic nemá: [NEXT.md](NEXT.md).
