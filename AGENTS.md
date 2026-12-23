# AGENTS.md

Guidance for AI coding agents working in this repository. `CLAUDE.md` is a symlink to
this file.

Make sure to also read [`README.md`](README.md) for the human-facing docs.

## Project overview

The main board of the UHasselt solar cooker testing station: a shield for the Arduino
UNO R4 WiFi, with the Adafruit MAX31865 (three times), BME680, DS3231 and microSD
breakouts drawn onto it as schematic sheets. There is no code: the repo is a KiCad
project, checked by KiBot in CI through the shared workflows in
[kicad-ci](https://github.com/solar-cooker-UHasselt/kicad-ci).

Changes to the board setup, CI or docs are made and tested in the reference repo,
[kicad-adafruit-ds3231](https://github.com/solar-cooker-UHasselt/kicad-adafruit-ds3231),
first, then copied here.

## Repository map

```
testing-station.kicad_pro # project: board setup, pinned libraries, revision
testing-station.kicad_sch # schematic, top-level sheet
BME680.kicad_sch          # sub-sheets, one per breakout circuit (MAX31865 used three
DS3231.kicad_sch          #   times), named after the breakouts
MAX31865.kicad_sch
microSD.kicad_sch
testing-station.kicad_pcb # board layout
testing-station.kicad_dru # custom DRC rules, a copy from kicad-common (just rules)
drawing_sheet.kicad_wks   # title block and logos, this repo's own copy
sym-lib-table             # symbol library: solar_cooker from kicad-common
fp-lib-table              # footprint library: solar_cooker from kicad-common
kicad-common/             # git submodule, own symbols, footprints and 3D models
justfile                  # ERC, DRC, PDFs, local CI
.github/workflows/        # thin wrappers calling kicad-ci at @v1
.github/CODEOWNERS        # who approves pull requests
renovate.json             # org Renovate settings, plus the kicad-common submodule
docs/                     # guides: Eagle to KiCad, PCB manufacturing, KiCad tools
.agents/                  # commit and documentation conventions
```

## Where things live

| To change…                                   | Edit                                                                     |
| -------------------------------------------- | ------------------------------------------------------------------------ |
| The circuit around the breakouts             | `testing-station.kicad_sch` in KiCad, then F8 to the board               |
| A breakout circuit                           | its sub-sheet, e.g. `DS3231.kicad_sch`, then F8                          |
| Placement, routing, zones                    | `testing-station.kicad_pcb` in KiCad                                     |
| An own symbol, footprint or 3D model         | the `kicad-common` repo, then update the submodule here                  |
| The DRC rules (board maker limits)           | `kicad-common/design-rules/`, then update the submodule and `just rules` |
| ERC/DRC in CI, the board page, KiBot outputs | the `kicad-ci` repo, then move its `v1` tag                              |
| Which kicad-ci workflows run, and when       | `.github/workflows/`                                                     |
| Dependency updates                           | `renovate.json`, shared settings in the org's `.github`                  |

The maintainer edits the schematic and board in KiCad. Agents read the files, run the
checks, and change text files (`sym-lib-table`, `.kicad_pro` fields, workflows, docs).

## Setup

```bash
git submodule update --init   # or: just setup
```

Needs KiCad 10 (`kicad-cli`) and just. `just ci` also needs act and Docker.

## Checks

```bash
just check   # rules copy current, ERC (top-level sheet), DRC with schematic parity
just ci      # the KiBot workflow locally with act, for workflow changes
just kiri    # the uncommitted changes next to the last commit, in the browser
```

After a change to the schematic or the board, run `just kiri` in the background to show
it to the maintainer. It keeps running until it is stopped.

Done when: ERC 0 errors, DRC 0 errors, 0 parity issues. Compare the counts with the
previous commit. `just ci` caches kicad-ci's `v1`: after the tag moves, clear it with
`rm -rf ~/.cache/act/solar-cooker-UHasselt-kicad-ci*`.

Before finishing, re-read the diff and check it follows existing patterns, is minimal
(nothing unrelated touched), and passes `just check`. (Our convention.)

## Tools

- **KiBot, through kicad-ci.** No `config.kibot.yml` here: kicad-ci's default config
  applies. The KiBot image is pinned in kicad-ci, not here.
- **kicad-happy.** Use its `kicad` skill for a design review of the schematic and
  board. House rules it does not know are in this file and `.agents/`.
- **Renovate.** Dashboard in issue #1, PRs open on weekends. It updates the
  `kicad-common` submodule to its latest `main` (`chore(lib)`). When that PR fails on
  the design rules, run `just rules` on its branch and commit. Its PR needs the same
  approval as any other (see Commit & PR guidelines): a maintainer approves it, or an
  admin merges with `gh pr merge … --admin`.
- **Lint, through kicad-ci.** `.github/workflows/lint.yml` runs actionlint, with
  ShellCheck on the `run:` scripts, when a file in `.github/workflows/` changes.

## Security

- No secrets: CI uses only the `GITHUB_TOKEN`, with `pages: write` and `id-token: write`
  for the board page.
- Never commit `*.kicad_prl`, lock files (`~*`), `tmp/` or generated outputs.
  `.gitignore` covers them.

## Commit & PR guidelines

**Never commit. Propose the message only**, and the maintainer reviews and commits
manually. Do not run `git commit` / `git push` / `git add` unless explicitly told to.
(Our convention.)

Use the `propose-commit` skill: Conventional Commits, one concern per commit, the
message handed over in `tmp/`. This repo's types, scopes and check:
[.agents/commit_conventions.md](.agents/commit_conventions.md). **Never use em dashes or
semicolons** in commit messages or any written output. (Our convention.)

Pull requests follow the org's
[CONTRIBUTING.md](https://github.com/solar-cooker-UHasselt/.github/blob/main/.github/CONTRIBUTING.md),
enforced by the org's
[rulesets](https://github.com/solar-cooker-UHasselt/.github/tree/main/rulesets).

## Documentation

Use the `check-docs` skill when writing or reshaping a README, a guide in `docs/` or an
agent file: one Diátaxis type per file, the README shape, naming. This repo's doc map,
exceptions and link check:
[.agents/documentation_conventions.md](.agents/documentation_conventions.md).
(Our convention.)

## Deployment

- The board page (renders, drawings, schematic and board PDF, interactive BOM, BOM
  CSV) is published to GitHub Pages by the `pages` job in `.github/workflows/kibot.yml`,
  from `main` only: every push that changes more than Markdown, and manual runs. Pull
  requests never publish.
  <https://solar-cooker-uhasselt.github.io/kicad-testing-station/>
- A pushed tag like `v3.2` makes a draft release of that order, by
  `.github/workflows/release.yml`. The tag must match the board revision. Only the
  maintainer tags and publishes. How it works: kicad-ci's README, "Release an order".

## References

- agents.md spec: <https://agents.md/>
- KiCad file formats: <https://dev-docs.kicad.org/en/file-formats/>
- Adafruit's design files (Eagle):
  <https://learn.adafruit.com/accessing-and-using-adafruit-pcb-design-files/finding-and-downloading>
- Arduino UNO R4 WiFi design files: <https://docs.arduino.cc/hardware/uno-r4-wifi/>
