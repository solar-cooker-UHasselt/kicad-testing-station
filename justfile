set shell := ["bash", "-euo", "pipefail", "-c"]

board := "testing-station"
rules := "eurocircuits-proto-6c"
rules_src := "kicad-common/design-rules/" + rules + ".kicad_dru"
opener := if os() == "macos" { "open" } else { "xdg-open" }
kiri_home := env("KIRI_HOME", home_directory() / ".local/share/kiri")

# List the recipes
[private]
default:
    @just --list

# Fetch the kicad-common library submodule
setup:
    git submodule update --init

# Run ERC on the schematic, fail on errors, full report in tmp/erc.rpt
[private]
erc:
    kicad-cli sch erc --severity-all -o tmp/erc.rpt {{ board }}.kicad_sch
    @if grep -q '; error$' tmp/erc.rpt; then echo "ERC found errors, see tmp/erc.rpt" >&2; exit 1; fi

# Run DRC with schematic parity and refilled zones, as CI does, fail on errors, full report in tmp/drc.rpt
[private]
drc:
    kicad-cli pcb drc --refill-zones --severity-all --schematic-parity -o tmp/drc.rpt {{ board }}.kicad_pcb
    @if grep -q '; error$' tmp/drc.rpt; then echo "DRC found errors, see tmp/drc.rpt" >&2; exit 1; fi

# Copy the design rules from kicad-common to <board>.kicad_dru
rules:
    cp {{ rules_src }} {{ board }}.kicad_dru

# Check that <board>.kicad_dru matches its source in kicad-common
[no-exit-message]
[private]
rules-check:
    @cmp -s {{ rules_src }} {{ board }}.kicad_dru || { echo "{{ board }}.kicad_dru is out of date, run: just rules" >&2; exit 1; }

# Run the KiBot CI workflow locally with act
ci:
    act push -W .github/workflows/kibot.yml

# Check the design rules, then run ERC and DRC
check: rules-check erc drc

# Export the schematic to outputs/<board>-schematic.pdf
[private]
sch-pdf:
    kicad-cli sch export pdf -o outputs/{{ board }}-schematic.pdf {{ board }}.kicad_sch

# Export copper and silkscreen layers to outputs/<board>-board.pdf, one page per layer
[private]
pcb-pdf:
    kicad-cli pcb export pdf --mode-multipage --include-border-title --layers F.Cu,B.Cu,F.Silkscreen,B.Silkscreen --common-layers Edge.Cuts -o outputs/{{ board }}-board.pdf {{ board }}.kicad_pcb

# Export both PDFs
pdf: sch-pdf pcb-pdf

# Export both PDFs and open them
open: pdf
    {{ opener }} outputs/{{ board }}-schematic.pdf
    {{ opener }} outputs/{{ board }}-board.pdf

# Show the uncommitted changes in the browser with kiri, or the last commits: just kiri 5
kiri versions="2":
    @test -x "{{ kiri_home }}/bin/kiri" || { echo "kiri not found, run: git clone --recurse-submodules https://github.com/leoheck/kiri.git {{ kiri_home }}" >&2; exit 1; }
    KIRI_HOME="{{ kiri_home }}" PATH="{{ kiri_home }}/submodules/KiCad-Diff/bin:{{ kiri_home }}/bin:$PATH" kiri --remove --last {{ versions }} {{ board }}.kicad_pro
