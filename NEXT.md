# Dalších 6 problémů

Seznam ze 28. 12. 2026. Kritéria podle zadání: otevřené, formalizované, s nízkou diskusí a ověřené v registru, že tam nic není.

**Stav 28. 12. 2026 večer: všech 6 zpracováno v kole 3** (výsledky v [STATUS.md](STATUS.md) a [REPORT.md](REPORT.md)).
- Dodatečná rešerše otevřených FC PR a aiXiv ukázala, že kritérium „v registru nic není" nestačilo.
- U #1055 a #1073 existovala cizí rozpracování: v otevřených FC PR a na aiXiv. U #1203 a #463 jsou textové preprinty na aiXiv.
- Zcela bez cizí práce zůstaly jen #693 a #680.

## Jak jsem vybíral

1. **Strojový filtr**: [scripts/registry/select_next.py](scripts/registry/select_next.py) nad `data/problems.yaml` (stav ke dni stažení dat). Problém projde, jen když platí všechno z tohoto:
   - `status.state = open`,
   - `formalized.state = yes` (znění ve Formal Conjectures),
   - `formal_status.state = unformalized` (žádný Lean důkaz),
   - žádné příspěvky ani proof claims na fóru,
   - bez ceny,
   - bez odkazu v indexu registru Palomar ([results/data/registry/palomar_erdos_links_2026-12-28.tsv](results/data/registry/palomar_erdos_links_2026-12-28.tsv), 4677 záznamů do 25. 12. 2026),
   - FC soubor na HEAD `017f9f77ee75` má `@[category research open` a žádný `formal_proof`,
   - není mezi už řešenými (#588, #1052, #634, #99, #101, #159).

   Výsledek: **23 kandidátů** ([results/data/registry/next_candidates_2026-12-28.tsv](results/data/registry/next_candidates_2026-12-28.tsv)).
2. **Ruční kontrola** živých stránek erdosproblems.com (staženo 28. 12. 2026): počet komentářů, proof claims, *Recent developments*, datum poslední úpravy.
3. **Klíčová slova v Palomaru**: celý text (název a abstrakt) všech záznamů jsem prohledal podle formulací daného problému, protože záznam nemusí uvádět číslo. Shody, které jsem našel, se týkají jiných problémů. Jsou uvedené níže.

## Vybrané

| # | Zadání (zkráceně) | FC (HEAD `017f9f7`) | Web | Palomar | Proč |
|---|---|---|---|---|---|
| [1055](https://www.erdosproblems.com/1055) | Erdős–Selfridge třídy prvočísel podle $p+1$. Je v každé třídě nekonečně mnoho prvočísel? Jak se chová $p_r^{1/r}$? | `erdos_1055` + 2 varianty `research open`, `exists_p` `textbook` | 0 komentářů, 0 proof claims, bez Recent developments | nic (shody na „class r" jsou z jiných oborů) | Dobře počítatelné ($p_r$: 2, 13, 37, 73, 1021…, OEIS A005113). Nové členy jsou ověřitelný výsledek. |
| [1073](https://www.erdosproblems.com/1073) | $A(x)$ = počet složených $u<x$, pro které $u \mid n!+1$ pro nějaké $n$. Je $A(x)\le x^{o(1)}$? | `erdos_1073` `research open` | 0 / 0, naposledy upraveno 6. 10. 2025 | nic. Záznamy s $n!+1$ jsou o Brocardově rovnici $n!+1=m^2$ (#398) nebo o #936/#977, ne o složených dělitelích. | Počítatelné (A256519). Numerika růstu $A(x)$. |
| [693](https://www.erdosproblems.com/693) | Max. mezera mezi čísly z $[n,n^k]$, která mají dělitel v $(n,2n)$. Je $\le(\log n)^{O(1)}$? | `erdos_693` `research open` + 3 testy | 0 / 0 | nic | Počítatelné pro malá $n,k$ (A391118). Příbuzný #446 je vyřešený, takže tu jsou známé nástroje (Ford). |
| [463](https://www.erdosproblems.com/463) | Existuje $f\to\infty$ takové, že pro velká $n$ existuje složené $m$ s $n+f(n)<m<n+p(m)$? | `erdos_463` `research open` | 0 / 0 | nic (shody „least prime factor" jsou z #462 a modulárních Schurových čísel) | Počítatelné ($F(n)=\min_{m>n}(m-p(m))$, A401176). Příbuzný #385 je otevřený, bez Palomaru. |
| [1203](https://www.erdosproblems.com/1203) | $F(n)=\max_k \omega(n+k)\frac{\log\log k}{\log k}$. Platí $F(n)\to\infty$? | `erdos_1203` `research open`, `lower_bound` `research solved` (bez `formal_proof`) | 0 / 0, naposledy upraveno 7. 4. 2026 | nic. Příbuzný #679 má záznam PALOMAR-2026-10-18-000003 (vyvrácení silnější aditivní varianty #679), #1203 se netýká. | Konstrukce přes čínskou větu o zbytcích jsou dobře zkoumatelné kódem. Pozor na souvislost s #248, #679, #890. |
| [680](https://www.erdosproblems.com/680) | Existuje pro velká $n$ vždy $k$ s $p(n+k)>k^2+1$? | `erdos_680.parts.i`, `.parts.ii` `research open` | 0 / 0 | nic (shody na „p(n+k)", „k^2+1" jsou z #730, lonely runner a apolárních schémat) | Konečná část se dá ověřit kódem (pro $n\le N$ najít $k$). Bezpodmínečný důkaz je těžký (souvisí s Cramérovou hypotézou). Realistický výstup je numerika nebo protipříklad. |

## Náhradníci (prošli filtrem, ale mají výhradu)

| # | Výhrada |
|---|---|
| [430](https://www.erdosproblems.com/430) | Podle webu (upraveno 21. 12. 2026) je ekvivalentní první části [385](https://www.erdosproblems.com/385). Na problému se tedy nedávno pracovalo. Řešit spolu s #385. |
| [669](https://www.erdosproblems.com/669) | „Estimate" a limita $F_k(n)/n^2$ bez omezení na kolineární body. Souvisí s #101/#588, které tu jsou ověřené. Otázka je ale otevřeného typu. |
| [1053](https://www.erdosproblems.com/1053) | Je $k=o(\log\log n)$ pro $k$-dokonalá čísla? Těžká otázka, kódem se dá jen sbírat data. |
| [1181](https://www.erdosproblems.com/1181) | Sousední #457 (vyřešeno, Lean) a #663 (PALOMAR-2026-12-19-000156 vyvrátil variantu) jsou velmi aktivní (Tao, GPT-5.2 Pro). Vysoká šance, že na tom už někdo pracuje. |

## Vyřazené z 23 kandidátů

| # | Proč |
|---|---|
| 87, 200, 495, 558, 562, 568, 714, 830, 849 | Slavné nebo dlouho studované (Ramsey, AP prvočísel, Littlewood, Singmaster apod.). Nízký počet příspěvků na fóru tu neznamená, že jde o neobsazený problém. |
| 585 | *Recent developments*, upraveno 24. 12. 2026 |
| 813 | *Recent developments* (projekt tvrdí zlepšení dolní meze), upraveno 20. 12. 2026 |
| 187 | „Find the best function", otevřené zadání. Známé meze (Beck) jsou blízko. |
| 837 | Erdős–Simonovits, množina skoků $A_3$ pro 3-uniformní hypergrafy. Slavný a velmi těžký problém. |

Výběr je doporučení. Na žádném z těchto problémů jsem zatím nepracoval.
