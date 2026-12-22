# Port an Eagle design to KiCad

This repository uses design files from Adafruit and Arduino. The original design files from Adafruit are available [here](https://learn.adafruit.com/accessing-and-using-adafruit-pcb-design-files/finding-and-downloading). The Arduino UNO R4 WiFi CAD files can be found [here](https://docs.arduino.cc/hardware/uno-r4-wifi/).

The Adafruit PCB files were created with [Autodesk Eagle](https://www.autodesk.com/products/eagle/free-download), and the Arduino UNO R4 WiFi was created in [Altium Designer](https://www.altium.com/altium-designer). This repository uses [KiCad](https://www.kicad.org/download/), so the design files need to be migrated first.

## Import the Eagle project

> [!IMPORTANT]
> Before you start, make sure you download the source repository and place it on your PC.

1. Open KiCad and navigate to `File > Import Non-KiCad Project` and select `Eagle Project`.
2. Navigate to the Eagle project folder and select the `.sch` or `.brd` file. Choose a destination folder.
3. The Eagle project will open in KiCad. Select `Auto-Match Layers` when prompted to map the board layers.
4. If a popup message appears about unmapped layers, click `OK`.

> [!IMPORTANT]
> Don't forget to save both the PCB and schematic files to avoid losing your changes.


## Switching to Native KiCad Symbols

When importing from other EDA software, KiCad creates an import library with all the symbols. Migrate all symbols to a default KiCad library.

Common symbols available in the standard KiCad library:

- Buttons
- Capacitors
- LEDs
- Pin headers
- Power symbols (GND, VCC, +3.3V, etc.)
- Resistors
- Test points

> [!TIP]
> Many ICs are in the standard KiCad library too, so search there first. A symbol it does not have goes into [kicad-common](https://github.com/solar-cooker-UHasselt/kicad-common), see [Adding a Part to kicad-common](#adding-a-part-to-kicad-common).

### Replacing a Symbol

1. Double-click on the symbol and select `Change Symbol`.
2. Click on `New library identifier` and find the correct symbol in the KiCad libraries. Rewire if necessary.

### Replacing a Footprint

> [!IMPORTANT]
> Ensure the component is available from [DigiKey](https://www.digikey.com/), [Mouser](https://eu.mouser.com/), or a supplier listed [here](https://www.eurocircuits.com/eurocircuits-preferred-component-suppliers/).

1. Find your component in KiCad's own library, by its part number or its [standard package](https://en.wikipedia.org/wiki/List_of_integrated_circuit_packaging_types). If KiCad does not have it, add it to kicad-common first, see below.
2. In the schematic, double-click the symbol and link the footprint.
3. In the PCB layout, select `Tools > Update PCB from Schematic` (shortcut F8). Read the list of changes before you click `Update PCB`: only the footprint you replaced should change.
4. Check the position and orientation of the new footprint, since its origin can be elsewhere, and that pin 1 is still in the same place.
5. Run `just check`.

### Adding a Part to kicad-common

Own symbols, footprints and 3D models are shared by all boards in [kicad-common](https://github.com/solar-cooker-UHasselt/kicad-common), mounted here as a submodule at `kicad-common/`. Add only what KiCad does not have.

1. Look for the footprint and 3D model online:
   - [Component Search Engine](https://componentsearchengine.com/)
   - [SnapEDA (preferred)](https://www.snapeda.com/)
   - [Ultra Librarian](https://www.ultralibrarian.com/)
   - [Octopart](https://octopart.com/)
2. Check the pads and pins against the manufacturer's datasheet. Downloaded parts can be wrong.
3. Add the part to a clone of the `kicad-common` repo, with a row in its register, and run `just klc` there. Its [README](https://github.com/solar-cooker-UHasselt/kicad-common#readme) shows where each file goes.
4. Once it is on `main` there, update the submodule in this repo and commit the new pointer:

   ```bash
   git submodule update --remote kicad-common
   git add kicad-common
   ```

5. The part is now in the `solar_cooker` library in KiCad.

> [!TIP]
> Click on a symbol in the schematic to highlight it in the PCB layout.
