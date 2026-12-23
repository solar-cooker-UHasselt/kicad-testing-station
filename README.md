# kicad-testing-station

[![ERC/DRC](https://img.shields.io/github/actions/workflow/status/solar-cooker-UHasselt/kicad-testing-station/kibot.yml?branch=main&event=push&label=ERC%2FDRC)](https://github.com/solar-cooker-UHasselt/kicad-testing-station/actions/workflows/kibot.yml)
[![KiCad 10](https://img.shields.io/badge/KiCad-10-314CB0)](https://www.kicad.org/download/)
[![Renovate](https://img.shields.io/badge/dynamic/regex?url=https%3A%2F%2Fapi.github.com%2Frepos%2Fsolar-cooker-UHasselt%2Fkicad-testing-station%2Fissues%2F1&search=currently%20has%20%28no%20open%20or%20pending%29%20branches%7C%23%23%20%28Pending%20Approval%7CAwaiting%20Schedule%7CRate-Limited%7CErrored%7COpen%29&replace=%241%242&label=renovate&logo=renovatebot)](https://github.com/solar-cooker-UHasselt/kicad-testing-station/issues/1)

The main board of the [solar cooker](https://github.com/solar-cooker-UHasselt) testing
station: a shield for the
[Arduino UNO R4 WiFi](https://docs.arduino.cc/hardware/uno-r4-wifi/) that logs how a
solar cooker performs. With the firmware
([arduino-code](https://github.com/solar-cooker-UHasselt/arduino-code)) it records:

- the temperature in three pots, with PT100 probes on three MAX31865 circuits
- the solar irradiance, with a pyranometer
- the wind speed, with an anemometer
- the outside temperature, with an AM2315C sensor
- the air pressure and humidity inside the box, with a BME680

Every measurement goes to a CSV file on a microSD card, stamped by a DS3231 real-time
clock, and shows on an LCD. The MAX31865, BME680, DS3231 and microSD circuits are
Adafruit's breakouts, drawn onto the shield as schematic sheets. Each also has its own
repo, see the [board overview](https://solar-cooker-uhasselt.github.io/). The sensors outside the box
connect to screw terminals, the LCD to an 18-pin FPC connector.

[![3D render of the board, top side](https://solar-cooker-uhasselt.github.io/kicad-testing-station/testing-station-render-top.png)](https://solar-cooker-uhasselt.github.io/kicad-testing-station/)

- [Board page](https://solar-cooker-uhasselt.github.io/kicad-testing-station/): 3D
  renders, drawings, schematic and board PDF, interactive BOM and the BOM CSV for
  Eurocircuits, rebuilt by CI on every push to `main`
- [Past orders](https://github.com/solar-cooker-UHasselt/kicad-testing-station/releases): the files of
  each version we ordered
- [Port an Eagle design to KiCad](docs/eagle_to_kicad.md): how the Adafruit and
  Arduino parts were brought into KiCad, and replacing symbols and footprints
- [PCB manufacturing](docs/pcb_manufacturing.md): the Eurocircuits BOM and checking
  part availability
- [KiCad tools](docs/kicad_tools.md): Freerouting, KiBot, KiKit and Kiri

## Installation

### Requirements

- [KiCad 10](https://www.kicad.org/download/), to open and edit the board
- [git](https://git-scm.com), to clone the repo with its library
- Optional, for the checks: [just](https://just.systems)

### Clone

Own symbols, footprints and 3D models come from
[kicad-common](https://github.com/solar-cooker-UHasselt/kicad-common), a git submodule
at `kicad-common/`. Clone with it:

```bash
git clone --recurse-submodules https://github.com/solar-cooker-UHasselt/kicad-testing-station.git
```

Or, in a clone made without it:

```bash
git submodule update --init
```

## Usage

Open `testing-station.kicad_pro` in KiCad 10. The schematic, with a sheet per breakout
circuit, and the board open from there.

Before committing, run ERC and DRC (DRC includes the Eurocircuits PCB proto limits),
reports in `tmp/`:

```bash
just check
```

`just --list` shows the other recipes: PDFs, and the CI workflow run locally.

## Contributing

Branches, pull requests, approval and commits work as in every repo of the org, see
[CONTRIBUTING.md](https://github.com/solar-cooker-UHasselt/.github/blob/main/.github/CONTRIBUTING.md).
Specific to this repo:

- CI runs ERC and DRC on every pull request, through the shared workflows in
  [kicad-ci](https://github.com/solar-cooker-UHasselt/kicad-ci). A push to `main` that
  changes more than Markdown also rebuilds the board page.
- Types, scopes and the ERC/DRC check for commits are in
  [.agents/commit_conventions.md](.agents/commit_conventions.md).
- Changes to the board setup, CI or docs are made and tested in
  [kicad-adafruit-ds3231](https://github.com/solar-cooker-UHasselt/kicad-adafruit-ds3231)
  first, then copied here.

## Authors and acknowledgment

The breakout circuits are Adafruit's designs, by Limor Fried/Ladyada for Adafruit
Industries, changed as listed in our repo of each breakout:

| Circuit  | Adafruit's source                                                                                                    | Changes                                                                                                                |
| -------- | -------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------- |
| BME680   | [Adafruit-BME680-PCB](https://github.com/adafruit/Adafruit-BME680-PCB)                                               | [kicad-adafruit-bme680](https://github.com/solar-cooker-UHasselt/kicad-adafruit-bme680#authors-and-acknowledgment)     |
| DS3231   | [Adafruit-DS3231-Precision-RTC-Breakout-PCB](https://github.com/adafruit/Adafruit-DS3231-Precision-RTC-Breakout-PCB) | [kicad-adafruit-ds3231](https://github.com/solar-cooker-UHasselt/kicad-adafruit-ds3231#authors-and-acknowledgment)     |
| MAX31865 | [Adafruit-MAX31865-PCB](https://github.com/adafruit/Adafruit-MAX31865-PCB)                                           | [kicad-adafruit-max31865](https://github.com/solar-cooker-UHasselt/kicad-adafruit-max31865#authors-and-acknowledgment) |
| microSD  | [MicroSD-breakout-board](https://github.com/adafruit/MicroSD-breakout-board)                                         | [kicad-adafruit-microsd](https://github.com/solar-cooker-UHasselt/kicad-adafruit-microsd#authors-and-acknowledgment)   |

The shield follows Arduino's
[UNO R4 WiFi design files](https://docs.arduino.cc/hardware/uno-r4-wifi/). The board
is by Lowie Van Vyve for the UHasselt solar cooker project.

## License

[CC BY-SA 4.0](LICENSE). Adafruit's breakout designs are licensed CC BY-SA 3.0, which
allows adaptations like this board under a later version with the same terms. Arduino's
UNO R4 WiFi design files, including the 3D model `ABX00087.step` in
[kicad-common](https://github.com/solar-cooker-UHasselt/kicad-common), are licensed
CC BY-SA 4.0.
