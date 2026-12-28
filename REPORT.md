# Report z bezobslužného běhu (2026-12-28, kola 1–3)

> Nic z tohoto repa není ověřený důkaz, dokud to nepotvrdí Lean nebo člověk.
> - **Cizí Lean důkazy**, které jsem sám postavil a zkontroloval nástrojem `lake comparator`: #588 (a z něj #101), dílčí výsledek k #99 (Stewart), varianta `exists_p` k #1055 (dva cizí důkazy) a odhad $A(x)\ll x/\log x$ k #1073 (nulltakt). Lean důkaz prvočíselného případu #634 jsem postavil a zkontroloval jeho axiomy.
> - **Vlastní Lean soubory:** odvození #101 z #588, lemma o dosažitelnosti u #1052, důkaz varianty `exists_p` u #1055 (bez prvenství, viz níže) a **důkaz varianty `lower_bound` u #1203** (Comparator OK).

## Metrika

Metrika: počet problémů s výsledkem, tj. nalezený zdroj, ověřený protipříklad nebo důkaz s kontrolovanými kroky.

**Celý problém: 2 z 12** (#588, #101: nalezen zdroj řešení, ověřeno Leanem a comparatorem).

**Ověřený dílčí výsledek: dalších 5 z 12:**
- #634: prvočíselný případ, Lean postaven, axiomy standardní;
- #99: Stewartova implikace, Comparator OK;
- #1055: varianta `exists_p`, vlastní Lean důkaz + 2 cizí, Comparator OK u všech tří;
- #1073: $A(x)\ll x/\log x$, cizí Lean důkaz, Comparator OK;
- #1203: varianta `lower_bound` ($F(n)\ge1-\varepsilon$), **vlastní Lean důkaz**, Comparator OK proti dvěma zněním.

**Bez výsledku** (zkoušeno, data ověřená nezávislým skriptem): #1052, #159, #693, #463, #680.

Ověřený protipříklad: 0. Vlastní důkaz s kontrolovanými kroky celého problému: 0.

| Problém | Stav | Výsledek | Typ výsledku | Pokusy |
|---|---|---|---|---|
| [#588](results/588.md) | výsledek | kladně pro každé $k\ge4$: Lean důkaz (PALOMAR-2026-12-18-000143), mnou přestavěn, Comparator OK | ověřeno cizí řešení (Lean) | — |
| [#101](results/101.md) | výsledek | případ $k=4$ důkazu #588, znění z Formal Conjectures odvozeno v Lean | ověřeno cizí řešení (Lean) | — |
| [#634](results/634.md) | částečně | prvočísla: $p$ jde ⇔ $p=2,3$ nebo $p\equiv1\pmod 4$; **19 nejde** (Beeson–Roşu v4). Jejich Lean důkaz jsem postavil (1180 modulů), `prime634cor` má jen standardní axiomy. Složená $n$ otevřená. Dva cizí repozitáře se složenými $n$ jsou neověřené. | nalezen zdroj (dílčí) + Lean build | — |
| [#1052](results/1052.md) | zkoušeno | otevřené. Šesté UPN, pokud existuje, má prvomocninnou složku $>10^{11}$. Lemma, na kterém hledání stojí, je v Lean. | dílčí výpočet | 5/5 |
| [#99](results/99.md) | zkoušeno | otevřené. **Ověřeno cizí dílčí řešení:** Lean výsledek Stewarta (Palomar), konečně mnoho optim ⇒ ano. Mnou postaven, Comparator OK (jádra Lean + nanoda). Numerika $n\le40$; $n=9..13$ souhlasí s počítačovými důkazy na aiXiv. | ověřené cizí dílčí řešení + numerika | 3 |
| [#159](results/159.md) | zkoušeno | otevřené, **nikdo nic nemá** (i po kontrole aiXiv a FC PR). Polaritní grafy ($q\le13$) mají $\alpha\approx0.8N^{3/4}$, takže protipříklad nejsou. | — | 4 |
| [#1055](results/1055.md) | zkoušeno + dílčí | otevřené. **Varianta `exists_p`** (v každé třídě je prvočíslo): vlastní Lean důkaz a dva starší cizí (FC PR #11225, earakely přes PR #8909), u všech tří Comparator OK. Třídy všech prvočísel do $4\cdot10^9$ ($p\pm1$), shoda s A005113 a A056637. | ověřeno cizí řešení varianty + vlastní Lean (bez prvenství) + data | 3 |
| [#1073](results/1073.md) | zkoušeno + dílčí | otevřené. **$A(x)\ll x/\log x$**: cizí Lean důkaz (nulltakt, FC PR #10801), Comparator OK. Všechna složená $u<10^{11}$ s $u\mid n!+1$: $A(10^{11})=11602$, $A(x)\approx24\sqrt x/\log^2x$. Seznam ověřen 4 nezávislými způsoby. | ověřeno cizí dílčí řešení + data | 2 |
| [#693](results/693.md) | zkoušeno | otevřené, **nikdo nic nemá**. Max. mezery vždy $\le1.73(\log n)^2$ ($n\ge30$), pro $k=2$, $n\ge1000$ $\le0.62(\log n)^2$. Protipříklad k $(\log n)^{O(1)}$ nenalezen. | data | 2 |
| [#1203](results/1203.md) | **dílčí: vlastní Lean důkaz** | otevřené ($F(n)\to\infty$). FC varianta `lower_bound` ($F(n)\ge1-\varepsilon$, ve FC `sorry`) dokázána v Lean 4. Comparator OK pro znění na HEAD i z FC PR #8571. Textové důkazy silnějších verzí jsou na aiXiv (Yi Yu), formální důkaz jsem nenašel. | vlastní důkaz s kontrolovanými kroky (varianta) | 2 |
| [#463](results/463.md) | zkoušeno | otevřené. $G(n)$ a $s(n)=n-F(n)$ pro všechna $n\le10^{10}$. $G(n)=0$ naposledy při $n=19380$, $\min G/\sqrt n$ na dyadických intervalech roste k $0.79$, $\max s/\sqrt n\to1$. Verze „skoro všechna $n$" je textově na aiXiv (Tong). | data | 2 |
| [#680](results/680.md) | zkoušeno | otevřené, **nikdo nic nemá**. Pro $116\le n\le10^{10}$ vždy existuje $k\le234$ s $p(n+k)>k^2+1$ (výjimky jen $3,7,13,23,31,113,115$). $c^*(n)\ge1.279$ pro $n\ge10^4$. Obě části se redukují na otázky o mezerách mezi prvočísly. | data | 2 |

## Kolo 3 (2026-12-28 večer): problémy z NEXT.md

1. **#1055** (Erdős–Selfridgeovy třídy):
   - Lean důkaz FC varianty `Erdos1055.exists_p`: v každé třídě $r$ existuje prvočíslo. Comparator OK.
   - Dodatečně jsem v otevřených FC PR našel dva starší cizí důkazy téže varianty a oba jsem ověřil comparatorem. Zapsáno jako **ověřeno cizí řešení**, můj důkaz je nezávislý, ale bez prvenství.
   - Výpočet tříd do $4\cdot10^9$ v C, Python kontrola do $10^8$.
2. **#1073** ($u\mid n!+1$):
   - Výpočet všech složených $u<10^{11}$ (8 min, C). Kontrola: hrubá síla do $3\cdot10^7$, b-file A256519, přímé $n!\bmod u$ pro všech 11602 $u$, Jainův seznam do $10^{12}$.
   - Cizí Lean důkaz $A(x)\ll x/\log x$ (nulltakt) jsem napojil na znění z FC PR #10801 a ověřil comparatorem: **ověřeno cizí dílčí řešení**.
3. **#693** (mezery čísel s dělitelem v $(n,2n)$): max. mezery pro $k=2..5$, kontrola hrubou silou a A391118. Data podporují $(\log n)^{O(1)}$, protipříklad jsem nenašel.
4. **#1203** ($F(n)=\max_k\omega(n+k)\log\log k/\log k$):
   - **Vlastní Lean důkaz** FC varianty `lower_bound` (340 řádků; Čebyševovy odhady $\theta$ z Mathlibu, primoriálová konstrukce $k=2P-n\bmod P$).
   - Comparator OK pro znění na HEAD i pro přejmenované znění z FC PR #8571.
5. **#463 a #680** (nejmenší prvočinitel): jeden běh segmentovaného síta do $10^{10}$ (5 min). Kontrola: hrubá síla pro $n\le10^5$ (99999 shod), A401176 ($n\le10^4$) a 13 bodových kontrol extrémů zkusmým dělením.
6. **Oprava rešerše:**
   - Tvrzení „nikdo nic nemá" u #1055 a #1073 bylo chybné. Neprohledal jsem otevřené PR ve Formal Conjectures a server aiXiv, kde cizí rozpracování byla. Opraveno v results i STATUS.
   - Totéž jsem pak doplnil pro problémy z kol 1–2 (#588, #634, #99, #159, #1052). Žádný závěr se nezměnil: #159 zůstává „nikdo nic nemá" (aiXiv má jen novou dolní mez) a u #99 nové počítačové důkazy pro $n=9..13$ souhlasí s mou numerikou.
   - **Poučení:** rešerše = FC HEAD **+ otevřené FC PR** + Palomar + arXiv **+ aiXiv** + stránka a fórum problému.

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
| třídy #1055 do $4\cdot10^9$ | `scripts/1055/es_classes.c`; `scripts/1055/check_classes.py` (Python do $10^8$); OEIS A005113, A056637 |
| vlastní Lean `exists_p` (#1055) | `scripts/1055/verify_lean.sh`: `lake comparator`, jádra Lean + nanoda, standardní axiomy |
| cizí Lean `exists_p` (#1055, PR #11225 a earakely) | `scripts/1055/foreign/verify_foreign.sh`: stažení na pevném commitu, kontrola sha256, `lake comparator` |
| seznam $u<10^{11}$ (#1073) | `scripts/1073/check_list.py` (rozklad, přímé $n!\bmod u$), `scripts/1073/check_bruteforce.py` (do $3\cdot10^7$), b-file A256519, Jainův seznam |
| cizí Lean $A(x)\ll x/\log x$ (#1073, nulltakt) | `scripts/1073/foreign/verify_foreign.sh`: sha256, most na znění FC PR #10801, `lake comparator` |
| mezery #693 | `scripts/693/check_gaps.py` (hrubá síla), OEIS A391118 |
| vlastní Lean `lower_bound` (#1203) | `scripts/1203/verify_lean.sh`: `lake comparator` pro znění na HEAD i z PR #8571, jádra Lean + nanoda |
| $G$, $s$, $K$, $c^*$ (#463, #680) | `scripts/463_680/check_small.py` + `compare_small.py` ($n\le10^5$), OEIS A401176, `spot_check.py` (extrémy do $10^{10}$) |

## Co čeká na člověka (podrobně v [BLOCKED.md](BLOCKED.md))

1. Přečíst formální zadání #588/#101, #634 (`CongruentDissection`) a #99 (Stewart) a potvrdit, že odpovídají otázkám. Kontrola v repu je strojová a AI, ne lidská.
2. Spojovací krok lemmatu u #1052 (že množina nedosažených složek splňuje předpoklad Lean věty) je textový.
3. Google Scholar nebyl dostupný (403).
4. `.github/workflows/lean.yml` je připravený jen na ruční spuštění a nespouštěl jsem ho.
5. Kolo 3: přečíst formální zadání `Erdos1055.exists_p`, `erdos_1203.variants.lower_bound` (HEAD i PR #8571) a znění z FC PR #10801 (#1073). Zkontrolovat, že odpovídají tvrzením v results. Kontrolu shody dělala AI.
6. Popisy a recenze FC PR jsem nečetl (GitHub API je pro FC v této session vypnuté), jen jejich commity. Preprinty na aiXiv jsem četl jen v abstraktu.

## Struktura výstupů

- `results/<číslo>.md`: co jsem zkoušel, co vyšlo, odkazy
- `results/data/<číslo>/`: logy a data výpočtů
- `scripts/<číslo>/`: kód (Python 3, C; CP-SAT potřebuje `ortools`)
- `scripts/registry/`: index registru Palomar a výběr do NEXT.md
- `STATUS.md`: přehledová tabulka a „kde nikdo nic nemá"
- `NEXT.md`: 6 problémů pro kolo 3 (všechny zpracované)
- `results/data/lit/`: dotazy a výsledky rešerší (arXiv, aiXiv)
