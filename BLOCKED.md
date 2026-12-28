# Blokováno / čeká na člověka

| Datum | Čeho se týká | Co je blokované | Co by pomohlo |
|---|---|---|---|
| 2026-12-28 | rešerše (všechny problémy) | Google Scholar vrací z tohoto prostředí HTTP 403. Rešerše proto běží přes arXiv, erdosproblems.com a webové vyhledávání. | ruční kontrola na Scholaru |
| 2026-12-28 | #588, #101 (a další Lean tvrzení) | Nezávislé přestavění Lean důkazů. Session nesmí číst cizí GitHub repozitáře (připojení `tokengr1nder/Erdos588` zamítnuto) a `github.com` vrací přes proxy 403, takže nejde stáhnout ani Mathlib. | Člověk spustí `lake build` na commitu z results/588.md, nebo povolí přístup k repozitáři. |
