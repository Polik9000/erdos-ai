# erdos-ai

Pokusy o otevřené Erdősovy problémy s pomocí AI: rešerše literatury, hledání protipříkladů kódem a kontrola tvrzení nezávislými skripty.

> [!WARNING]
> **Nic v tomto repozitáři není ověřený důkaz, dokud to nepotvrdí Lean nebo člověk.**
> Texty psala AI. Mohou obsahovat chyby v úvahách, ve výpočtech i v čtení literatury.
> Důkaz napsaný jen textem je tady návrh, ne výsledek.

## Zdroje

- Zadání a stav problémů: <https://www.erdosproblems.com>
- Databáze: <https://github.com/teorth/erdosproblems> (kopie v `data/problems.yaml`, stažena 2026-12-28)

## Struktura

| Cesta | Obsah |
|---|---|
| `STATUS.md` | přehled: problém, stav, výsledek, odkaz |
| `results/<číslo>.md` | co se zkoušelo, co vyšlo, odkazy |
| `scripts/` | hledací a ověřovací kód |
| `BLOCKED.md` | co nešlo udělat nebo čeká na rozhodnutí člověka |
| `REPORT.md` | souhrn běhu |
| `CLAUDE.md` | pravidla pro práci AI v repu |
| `.github/workflows/lean.yml` | připravený Lean build, jen ruční spuštění |
