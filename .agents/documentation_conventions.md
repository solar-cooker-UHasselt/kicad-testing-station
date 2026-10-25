# Documentation conventions

This repo's documentation rules. The shared conventions are the `check-docs` skill,
which reads this file first and follows it where the two differ.

## Doc map

Each document and the one type it is:

| File                                   | Type      |
| -------------------------------------- | --------- |
| `README.md`                            | how-to    |
| `AGENTS.md`                            | reference |
| `docs/eagle_to_kicad.md`               | how-to    |
| `docs/pcb_manufacturing.md`            | how-to    |
| `docs/kicad_tools.md`                  | reference |
| `.agents/commit_conventions.md`        | reference |
| `.agents/documentation_conventions.md` | reference |

## Where things go

- **`docs/`**: guides for working on the board, each linked from the README.
- **`.agents/`**: `commit_conventions.md` (types, scopes, the ERC/DRC check per
  commit), `documentation_conventions.md` (this file).

## Exceptions

- **KiCad project name.** The project and its files are named after the repo:
  `testing-station.kicad_pro`, `.kicad_sch`, `.kicad_pcb`, with a hyphen. KiCad names
  every output after the project (the PDFs, the renders on the board page), so a rename
  would change the board page's file URLs.
- **Sub-sheets.** Each is named after its breakout's main part, written as the part is
  printed: `BME680.kicad_sch`, `DS3231.kicad_sch`, `MAX31865.kicad_sch`,
  `microSD.kicad_sch`, as in the breakout repos.
- **Parts in `external/`.** Symbols, footprints and 3D models of one part are named
  after it or its manufacturer part number, as printed: e.g. `MAX31865.kicad_sym`,
  `MAX31865ATP+.kicad_mod`, `ABX00087.step`.
- **KiCad's own names.** `sym-lib-table` and `fp-lib-table` are the names KiCad looks
  for.

## Check

Every relative link in the repo's own Markdown resolves: the fallback link check in the
`check-docs` skill.
