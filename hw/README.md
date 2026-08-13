# Hardware — DisplayPort Rx to Tx Passthrough Design

This folder contains the Tcl scripts and source files needed to regenerate the Libero® SoC project for the DisplayPort Rx to Tx Passthrough Design on the PolarFire® Video Kit (MPF300T-1FCG1152E).

The design receives a DisplayPort stream on the sink connector, recovers the pixel clock and Main Stream Attributes, and retransmits the stream on the source connector. A Mi-V RV32 soft processor runs the firmware that handles AUX/HPD on both channels, link training, MSA pass-through, and pixel-clock genlock.

## Validation Environment

| Item | Reference |
| --- | --- |
| Libero® SoC Design Suite | See the release notes on the [GitHub Releases](https://github.com/microchip-fpga-solutions/mpf300-video-kit-dprx-dptx/releases) page |
| IP core versions | As specified in [`common/common.tcl`](common/common.tcl) |

## Directory Structure

```
hw/
├── script.tcl                          Top-level Libero build script
├── common/
│   └── common.tcl                      IP-core versions, tool profiles, device info
├── src/
│   ├── 1_create_design.tcl             Instantiates and wires IP cores, imports HDL
│   ├── 2_constrain_design.tcl          Imports I/O, timing, and floorplan constraints
│   ├── 4_implement_design.tcl          Runs synthesis, place-and-route, verifies timing
│   ├── 5_program_design.tcl            Generates the FlashPro Express programming job file
│   ├── cfg/
│   │   └── SNVM_DPRX_DPTX.cfg          Design-initialization client for the Mi-V program memory
│   ├── components/                     Per-IP configuration Tcls (DisplayPort Rx/Tx, XCVR, CCC, MIV, …)
│   ├── constraints/
│   │   ├── fp_constraints.pdc          Floorplan constraints (transceiver lane and PLL placement)
│   │   ├── io_constraints.pdc          I/O placement and standards
│   │   └── timing_constraints.sdc      Timing constraints
│   ├── hdl/
│   │   ├── dprx_10b_err_sync.v
│   │   ├── dprx_pixel_out.v
│   │   ├── lane_inversion.v
│   │   ├── reset_sync.v
│   │   └── reset_sync_rx.v
│   └── softconsole/
│       └── dprx_dptx_passthrough.hex   Pre-built Mi-V firmware image
|
```

## Running the Tcl Flow

To regenerate the Libero project from these scripts:

1. Launch Libero® SoC.
2. Click **Project** > **Execute Script…**.
3. Click **Browse** and select `script.tcl` from this `hw/` folder.
4. Click **Run**.

After successful execution, the Libero project is created inside this folder.

## Tcl File Descriptions

| File | Purpose |
| --- | --- |
| `script.tcl` | Top-level script. Creates the Libero project directory, sets the target device (MPF300T-1FCG1152E), project name, and tool profiles, then invokes the scripts below in order to complete the full Libero design flow. |
| `common/common.tcl` | Central table of IP-core versions, tool profiles, and device information used by every downstream script. Update this file when moving to a new Libero or IP release. |
| `src/1_create_design.tcl` | Executes every core-configuration Tcl under `src/components/`, imports the HDL files from `src/hdl/`, and wires up the top-level SmartDesign. Components are sourced bottom-up: the configured IP cores first, then each SmartDesign level, ending with the `Passthrough_top` root. |
| `src/2_constrain_design.tcl` | Imports the constraints files from `src/constraints/` into the Libero project, derives the component constraints, and associates both sets with Synthesis, Place and Route, and Timing Verification. |
| `src/4_implement_design.tcl` | Runs synthesis, place-and-route, and timing verification. |
| `src/5_program_design.tcl` | Loads the Mi-V firmware image into the program memory client, generates the design-initialization data, and exports the FlashPro Express programming job file. |

## Updating for a New Libero or IP Release

To port this design to a newer Libero SoC or IP release:

1. Update the IP core version numbers in [`common/common.tcl`](common/common.tcl). 
2. Re-run the Tcl flow in the target Libero version.

If the flow fails after the update, check the following:

- **Libero-related errors** — review the Libero release notes for changes to design components, tools, or Tcl commands.
- **IP-core-related errors** — review the IP handbook and release notes for changes to configuration parameters, ports, or their functionality. Update the corresponding component Tcl under `src/components/` if the IP's configuration interface has changed.


For Tcl command syntax, see the *Libero SoC Tcl Command Reference Guide*.

## Support
-----------------------------------------------------------------------------------------------------------------------------------------
For questions about the Tcl flow or the design source, contact [Microchip Technical Support](https://www.microchip.com/support).
