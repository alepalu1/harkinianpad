# PROGRESS (memoria tra sessioni)

Fonte di verità del codice: `extras/harkinianpad-extras.patch` (soh/) + `extras/harkinianpad-lus.patch` (libultraship) + `extras/build.yml` / `extras/mac-build.yml` (copiati in `.github/workflows/`). Piano completo: `ROADMAP.md`.

## Già fatto (prima di ROADMAP.md)
- A-D: Sprint, Roll I-Frames (dodge Souls), Jump Button, Epona Boost+, Better Z-Targeting, Enhanced Lock-On Reticle, Better Sword Trail, More Particles, Terrain Effects, Zone Atmosphere, Charged Attack Effects, Heavy Hits (+camera shake), Navi Hint on Request / Navi quiet, Effects Style.
- G: Boss Rematches (HPRematch.cpp): difficoltà crescente, ricompense, salvataggio protetto.
- Grafica Metal (iPad/Mac): post-processing (ACES, grading, bloom 1/4, CAS, rim light da depth) + acqua animata. CVar `gEnhancements.HPGfx.*`, spenti di default.
- Build: iPad su `macos-15`, Mac su `macos-15` (macos-latest era saturo). Pipeline: patch soh + patch LUS con hash fissati (`EXTRAS_SHA256`, `LUS_SHA256`), test shader con `xcrun metal`.
- Non fatti dal vecchio piano: E (modalità foto/cinema), F (schivata perfetta con slow motion) -> da valutare nel Gruppo 8.

## Dove sono i menu
Tutti i extras sono in `soh/soh/SohGui/SohMenuEnhancements.cpp`, scheda Enhancements > Quality of Life, sezione "HarkinianPad Extras" (testi oggi in inglese, sparsi nel codice).

## Decisioni
- Testo nuovo in italiano via tabella di stringhe (da creare nel Gruppo 0).
- Niente ROM/file di gioco/pack nel repo. Build solo nel repo privato `alepalu1/harkinianpad-private`; branch di lavoro `claude/harkinianpad-mod-pack-virwdb`.
- Rigenerare patch: scratch tree `/tmp/claude-0/-home-user-harkinianpad/63ef9e13-2ea0-5dcc-8ea3-33977b62fc57/scratchpad/src/sw` (può sparire: in tal caso riapplicare le patch su sources/Shipwright).

## Prossimo passo
Gruppo 0 (menu "Extra"): mostrare piano breve e aspettare ok.
