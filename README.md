# PolarFire® FPGA DisplayPort Passthrough Reference Design

<a name="introduction"></a>
## Introduction

This repository contains a PolarFire® FPGA DisplayPort passthrough reference design built on Microchip's PolarFire FPGA Video and Imaging Kit. The design connects a DisplayPort source to a DisplayPort sink, receiving and retransmitting DisplayPort video, audio, and timing entirely within the fabric of the energy-efficient MPF300T PolarFire Field-Programmable Gate Array (FPGA), using a single shared PolarFire transceiver quad running the receiver and transmitter in independent Tx/Rx mode.

The design supports DisplayPort link rates from RBR (1.62 Gbps) up to HBR2 (5.4 Gbps) across up to four lanes, negotiating automatically to match both the upstream source and the downstream sink. Its fabric-resident architecture keeps pixel data out of processor software and off an external frame buffer, delivering low-latency, glitch-free video suitable for display and source bring-up, DisplayPort interoperability evaluation, and as a starting point for custom DisplayPort designs. By leveraging Microchip's PolarFire transceiver, DisplayPort Rx IP, DisplayPort Tx IP, dynamic clock-conditioning resources, and a Mi-V RV32 soft processor, this reference design provides a complete, working example of a DisplayPort receive-and-retransmit path on PolarFire.

This repository describes the implementation of a DisplayPort receiver-to-transmitter video path on the PolarFire FPGA, with the following functions:

- **Dynamic Link, Lane, and Resolution Adaptation**: Automatically negotiates the downstream link rate and lane count from the upstream source's locked configuration (RBR/HBR/HBR2, up to four lanes), and dynamically reconfigures the pixel clock and video timing in real time whenever the source resolution or refresh rate changes, without manual intervention or a design reset.
- **Plug-and-Play Operation**: Users can connect DisplayPort sources and sinks with varying capabilities, including USB Type-C DP Alt Mode sources, and the design automatically trains both links and follows source changes without requiring configuration changes.
- **Monitoring and Diagnostics**: UART messages report link training progress, negotiated rate and lane count, hot-plug events, and pixel-clock servo state, including detection of training failures and insufficient link bandwidth — see [Appendix D: Troubleshooting Guide](#appendix-d-troubleshooting-guide).

<a name="displayport-passthrough-pipeline"></a>
### DisplayPort Passthrough Pipeline

The DisplayPort passthrough is a hardware video pipeline that receives an encoded DisplayPort stream, recovers RGB pixels and timing, and retransmits the live stream on a downstream DisplayPort output. In this design, the receiver exports a four-pixels-per-clock RGB stream together with video-valid, horizontal-sync, and vertical-sync signals.

The recovered RGB stream is carried through the FPGA fabric to the DisplayPort transmitter. DisplayPort audio is forwarded from the receiver to the DisplayPort transmitter through an AXI4-Stream interface.

<a name="key-benefits-of-displayport-passthrough"></a>
### Key Benefits of DisplayPort Passthrough

- Retransmits a recovered DisplayPort stream on a downstream DisplayPort output
- Keeps the pixel path in FPGA fabric for low-latency streaming
- Eliminates the need for external DDR frame buffering and software frame copies
- Supports four DisplayPort lanes and four pixels per clock in the video datapath
- Uses Mi-V firmware for DisplayPort AUX, DPCD, link-training, and pixel-clock control
- Forwards DisplayPort audio to the downstream DisplayPort interface
- Provides a prebuilt FlashPro Express programming job for board evaluation

## Table of Contents

- [Introduction](#introduction)
  - [DisplayPort Passthrough Pipeline](#displayport-passthrough-pipeline)
  - [Key Benefits of DisplayPort Passthrough](#key-benefits-of-displayport-passthrough)
- [Features](#features)
- [Design Overview](#design-overview)
- [Demo Requirements](#demo-requirements)
- [Demo Prerequisites](#demo-prerequisites)
- [Demo Setup](#demo-setup)
  - [Jumper Settings and Board Setup](#jumper-settings-and-board-setup)
  - [Software Setup](#software-setup)
  - [Demo Applications](#demo-applications)
- [Design Resource Utilization](#design-resource-utilization)
- [Design Description](#design-description)
  - [Hardware Implementation](#hardware-implementation)
    - [Clock Architecture](#clock-architecture)
    - [Reset Architecture](#reset-architecture)
    - [Transceiver and IP Configuration](#transceiver-and-ip-configuration)
    - [DisplayPort Passthrough Pipeline Architecture](#displayport-passthrough-pipeline-architecture)
    - [DisplayPort Receiver Module](#displayport-receiver-module)
    - [DisplayPort Transmitter Module](#displayport-transmitter-module)
    - [Mi-V Processor Module](#mi-v-processor-module)
    - [Design Memory Map](#design-memory-map)
  - [Software Implementation](#software-implementation)
    - [Mi-V Firmware Architecture](#mi-v-firmware-architecture)
    
- [Appendix A: Running the Tcl Script](#appendix-a-running-the-tcl-script)
- [Appendix B: Programming with FlashPro Express](#appendix-b-programming-with-flashpro-express)
- [Appendix C: Mi-V Firmware Configuration, HEX Generation, and Memory Initialization](#appendix-c-mi-v-firmware-configuration-hex-generation-and-memory-initialization)
  - [Mi-V Firmware Configuration](#mi-v-firmware-configuration)
  - [HEX File](#hex-file)
  - [Updating the Firmware Image](#updating-the-firmware-image)
- [Appendix D: Troubleshooting Guide](#appendix-d-troubleshooting-guide)
  - [Link Training Issues](#link-training-issues)
  - [Video and Pixel-Clock Issues](#video-and-pixel-clock-issues)
  - [UART Diagnostic Messages](#uart-diagnostic-messages)
  - [Serial and UART Issues](#serial-and-uart-issues)
- [Glossary](#glossary)

<a name="features"></a>
## Features

The supported features of the DisplayPort passthrough design are as follows:

- **Single-Stream Transport (SST) operation** — the transmitter advertises MST disabled (`DPCD_MSTM_CTRL`) and operates as a single DisplayPort video/audio stream; Multi-Stream Transport is not supported.
- **Dynamic lane-count and link-rate switching** — link training automatically falls back across 4/2/1 lanes and HBR2/HBR/RBR rates to match the downstream sink, while mirroring the upstream source's negotiated rate.
- **DisplayPort Alt Mode sources over USB Type-C** — any source presenting a standard DisplayPort main link and AUX channel at the board's DP RX connector is supported, including a USB-C DP Alt Mode source connected through a Type-C-to-DisplayPort cable or adapter.
- **Dynamic resolution and refresh-rate switching** for the supported source modes (see [Table 4](#tested-configurations)) — the transmitter automatically reprograms its video timing to follow source changes without a design reset.
- **8 bits per color (8 bpc), RGB** video format.
- **2- to 8-channel LPCM audio output** — the channel count is set by the DisplayPort transmitter IP configuration; it is not switched dynamically by firmware.
- **Automatic bring-up ordering**: The firmware brings up the DisplayPort receiver first and waits for two consecutive ready polls of valid received MSA geometry before issuing the first downstream link training pass, so the design does not attempt to train the output link against an as-yet-undefined input.
- **RX-to-TX link-rate mirroring**: The downstream link rate is negotiated from the RX-locked source rate (clamped to the sink's capability) instead of a fixed target, so sources that only train at RBR or HBR still produce a correctly matched downstream link instead of the transmitter unconditionally requesting HBR2.
- **Dynamic MSA follow**: With measurement enabled (`g_MEAS_EN`), the transmitter automatically detects and reprograms its Main Stream Attributes and video timing in real time as the source resolution, frame rate, or link rate changes, without requiring a design reset.
- **Closed-loop pixel-clock regeneration**: The recovered video clock is regenerated on a dedicated PolarFire CCC (`PF_CCC_C3`) over the Dynamic Reconfiguration Interface 
- **UART diagnostics**: Build identification, link negotiation, DPCD/link-training progress, HPD events, and pixel-clock servo state are reported over a UART console for bring-up and field diagnostics.

<a name="design-overview"></a>
## Design Overview

The DisplayPort passthrough reference design implements an upstream DisplayPort receiver and a downstream DisplayPort transmitter connected through FPGA fabric. The DisplayPort receiver terminates the source link and recovers video timing, audio, and control information. The Mi-V processor manages the DisplayPort control plane, while the video stream is transported through dedicated FPGA logic.

<div align="center">

<img src="Images/DP-Passthrough-Demo-Design.svg" width="70%">

</div>

<p align="center"><b>Figure 1. DisplayPort Passthrough Demo Design</b></p>

<a name="demo-requirements"></a>
## Demo Requirements

<p align="center"><b>Table 1. Demo Requirements</b></p>

<div align="center">

| Requirement | Description |
|---|---|
| **PolarFire FPGA Video and Imaging Kit** | [MPF300-VIDEO-KIT-NS](https://www.microchip.com/en-us/development-tool/MPF300-VIDEO-KIT-NS) with MPF300T-1FCG1152 target device. The kit's on-board HDMI interfaces are not used by this design. |
| **DisplayPort FMC Daughter Card** | [VIDEO-DC-DP](https://www.microchip.com/en-us/development-tool/VIDEO-DC-DP) — provides the physical DisplayPort Rx and DisplayPort Tx connectors used by this design; installs on the Video and Imaging Kit's FMC connector (J14). |
| **DisplayPort Source** | Unencrypted PC, laptop, graphics card, or DisplayPort video generator used as the upstream source. HDCP is not enabled in this design. |
| **DisplayPort Display or Analyzer** | Connect to the DisplayPort Tx port on the DisplayPort FMC daughter card to observe the retransmitted stream. |
| **DisplayPort Cables** | Known-good cables for the input and output connections. |
| **FlashPro-compatible Programmer** | JTAG programmer used to program the PolarFire device. |
| **FlashPro Express** | [FlashPro Express](https://www.microchip.com/en-us/products/fpgas-and-plds/fpga-and-soc-design-tools/programming-and-debug/lab) used to program the supplied job file. |
| **Libero SoC** | [Libero SoC Design Suite](https://www.microchip.com/en-us/products/fpgas-and-plds/fpga-and-soc-design-tools/fpga/libero-software-later-versions) used to open, modify, and rebuild the design. |
| **PuTTY/TeraTerm/Minicom** | Optional serial terminal application for Mi-V UART diagnostics. |
| **Job File** | `dprx_dptx_passthrough.job`, packaged together with the firmware image in the release archive on the [GitHub Releases](https://github.com/microchip-fpga-solutions/mpf300-video-kit-dprx-dptx/releases) page. |
| **Firmware Image** | `dprx_dptx_passthrough.hex` initializes Mi-V program memory when rebuilding the design; also packaged with the job file in the same release archive on [GitHub Releases](https://github.com/microchip-fpga-solutions/mpf300-video-kit-dprx-dptx/releases) for use without rebuilding. |

</div>

> ***Important:*** The Libero SoC version and complete IP-core version list validated for each release are documented in the release notes on the [GitHub Releases](https://github.com/microchip-fpga-solutions/mpf300-video-kit-dprx-dptx/releases) page.

<a name="demo-prerequisites"></a>
## Demo Prerequisites

Before you begin:

1. Confirm that FlashPro Express is installed on the host PC and that the FlashPro programmer is detected by the operating system.
2. Download the packaged archive `mpf300-video-kit-dprx-dptx_vxxxx.x_Job_Hex.zip` for this release from the [GitHub Releases](https://github.com/microchip-fpga-solutions/mpf300-video-kit-dprx-dptx/releases) page. Extract it to obtain the programming `.job` file (`dprx_dptx_passthrough.job`) used with FlashPro Express and the firmware `.hex` file (`dprx_dptx_passthrough.hex`). See [Appendix B: Programming with FlashPro Express](#appendix-b-programming-with-flashpro-express).
3. Obtain the DisplayPort FMC daughter card (VIDEO-DC-DP) and install it on the Video and Imaging Kit's FMC connector (J14) before applying power — see [Jumper Settings and Board Setup](#jumper-settings-and-board-setup).
4. Prepare a DisplayPort source and a DisplayPort display or analyzer.
5. Use known-good cables for the DisplayPort input and output connections.
6. If UART diagnostics are required, configure a serial terminal for 115200 baud, 8 data bits, no parity, 1 stop bit, and no flow control.

<a name="demo-setup"></a>
## Demo Setup

This section describes the hardware and software setup required to run the DisplayPort passthrough demonstration on the PolarFire FPGA Video and Imaging Kit.

<a name="jumper-settings-and-board-setup"></a>
### Jumper Settings and Board Setup

Setting up the hardware involves installing the DisplayPort FMC daughter card (VIDEO-DC-DP) on the Video and Imaging Kit's FMC connector and verifying the kit's jumper settings. The daughter card carries both the DisplayPort Rx and DisplayPort Tx physical connectors used by this design; the Video and Imaging Kit's own on-board HDMI interfaces are not used.

The following figure shows the DisplayPort FMC daughter card.

<div align="center">

<img src="Images/DP-FMC-Card-Connector-Side.png" width="45%">

</div>

<p align="center"><b>Figure 2. DisplayPort FMC Daughter Card — DisplayPort Rx, DisplayPort Tx, and FMC Connector</b></p>

The following figure shows the daughter card installed on the Video and Imaging Kit, with the relevant jumpers and switches identified.

<div align="center">

<img src="Images/Video-Kit-With-DP-FMC-Card-Setup.png" width="55%">

</div>

<p align="center"><b>Figure 3. PolarFire Video and Imaging Kit with DisplayPort FMC Daughter Card Installed</b></p>

The following table lists the jumper and switch settings of the PolarFire Video and Imaging Kit used with this design.

<p align="center"><b>Table 2. Jumper and Switch Settings of the PolarFire Video and Imaging Kit</b></p>

<div align="center">

| Jumper / Switch | Position | Description |
|---|---|---|
| `J14` | DisplayPort FMC | FMC connector — the DisplayPort daughter card (DisplayPort Rx and DisplayPort Tx) connects here. |
| `J15` | Open (default) | SPI Target/Initiator mode selection. Default selects SPI Initiator. |
| `J17` | Open | 100 kΩ pull-down for TRSTn. |
| `J19` | Pin 1–2 (default) | Default: `XCVR_VREF` is connected to ground. |
| `J24` (Video Kit Rev 1) / `J6` (Video Kit Rev 2) | Pin 1–3 (default) | Default: VDDAUX4 voltage is set to 2.5 V. |
| `J25` | Pin 5–6 | Bank 4 voltage is set to 1.8 V. |
| `J28` | Pin 1–2 (default) | Default: programming and UART through the on-board FTDI USB bridge. |
| `J36` | Pin 1–2 (default) | Default: board powers up through the SW4 slide switch. |
| `SW4` | OFF or ON | Board power on/off slide switch. |
| `SW6` | OFF | User slide switch; default position is off. |
| `J20` | 12 V input | 12 V DC input to the board. |
| `J12` | USB-UART | USB-UART mini cable — used for both FlashPro Express programming and the optional Mi-V diagnostic UART. |

</div>

To set up the hardware, perform the following steps:

1. With the board powered off, connect the DisplayPort FMC daughter card to the FMC connector at `J14` on the PolarFire Video and Imaging Kit.
2. Connect the DisplayPort source to the **DisplayPort Rx** connector on the daughter card.
3. Connect a DisplayPort display or analyzer to the **DisplayPort Tx** connector on the daughter card.
4. Connect the host PC to the board using a USB mini cable at `J12`, for FlashPro Express programming and the optional Mi-V diagnostic UART.
5. Connect the 12 V power supply cable to `J20`.
6. Verify that the jumper and switch settings on the board are configured according to [Table 2](#jumper-settings-and-board-setup).
7. Power up the board using the `SW4` slide switch.
8. Program the PolarFire device — see [Appendix B: Programming with FlashPro Express](#appendix-b-programming-with-flashpro-express).

> ***Note:*** The Video and Imaging Kit's on-board HDMI Tx and HDMI Rx interfaces are not used by this design — only the DisplayPort Rx and DisplayPort Tx connectors on the FMC daughter card are active. Verify physical connector locations and jumper positions against the kit silkscreen and board documentation before applying power.

<a name="software-setup"></a>
### Software Setup

The following steps are required before running the demo. Refer to [Demo Requirements](#demo-requirements) for the complete list of host PC tools.

1. **Program the FPGA** — program the board with the supplied `dprx_dptx_passthrough.job` file using FlashPro Express; see [Appendix B: Programming with FlashPro Express](#appendix-b-programming-with-flashpro-express) for the full procedure.

2. **Set Up the Serial Console (Optional)**

   Video passthrough works without this step; connect the UART only if you want to observe receiver initialization, link training, and timing-change diagnostics.

   Connect the board UART to the host PC and open PuTTY, TeraTerm, Minicom, or an equivalent application using the following settings:

   - **Baud rate:** 115200
   - **Data bits:** 8
   - **Stop bits:** 1
   - **Parity:** None
   - **Flow control:** None

   The Mi-V firmware reports receiver initialization, dynamic pixel-clock activity, DisplayPort TX link training, and source timing changes through the UART interface.


<a name="demo-applications"></a>
### Demo Applications

The following demonstrations can be used to evaluate the passthrough pipeline.

<p align="center"><b>Table 3. List of Demos</b></p>

<div align="center">

| Demo | Description | Required Connections |
|---|---|---|
| **DisplayPort Passthrough** | Receives an upstream DisplayPort stream and retransmits the recovered video and DisplayPort audio to a downstream DisplayPort sink. | DP RX, DP TX, JTAG; UART optional |
| **Source Mode Change** | Uses the Mi-V DisplayPort driver to follow received MSA timing, reconfigure the dynamic pixel clock, and restart the DP output path when the source mode changes. | DP RX, DP TX, JTAG, UART recommended |

</div>

#### DisplayPort Passthrough Demo

1. Program the board using the supplied job file.
2. Connect the DisplayPort source to DP RX and the DisplayPort display to DP TX.
3. Enable the source output.
4. Wait for the upstream and downstream DisplayPort links to train.
5. Confirm that the source video appears on the downstream DisplayPort display.

The Mi-V firmware initializes the receiver first, waits for valid source timing, configures the pixel-clock CCC, and then performs downstream DisplayPort link training. The video pixels do not pass through the processor.

#### Source Mode Change Demo

The companion Mi-V driver tracks received DisplayPort MSA timing and configures the dynamic pixel-clock CCC from the recovered M/N values. When the source resolution, frame rate, or receiver link rate changes, the firmware reconfigures the DisplayPort output path as required.

<a name="tested-configurations"></a>
#### Tested Configurations

The IP and driver have been verified across the source formats below, run as **RGB, 8 bpc, over HBR2 (5.4 Gbps) on four lanes**, with **48 kHz LPCM audio**. The driver also follows live changes between these modes automatically (`g_MEAS_EN = 1`).

<p align="center"><b>Table 4. Tested Configurations</b></p>

<div align="center">

| Resolution | Refresh Rate | Pixel Clock | H × V Total |
|---|---:|---:|---:|
| 3840 × 2160 | 60 Hz | 594.00 MHz | 4400 × 2250 |
| 3840 × 2160 | 50 Hz | 594.00 MHz | 5280 × 2250 |
| 3840 × 2160 | 30 Hz | 297.00 MHz | 4400 × 2250 |
| 3840 × 2160 | 25 Hz | 297.00 MHz | 5280 × 2250 |
| 3840 × 2160 | 24 Hz | 297.00 MHz | 5500 × 2250 |
| 2560 × 1080 | 120 Hz | 373.00 MHz | 2720 × 1144 |
| 2560 × 1080 | 60 Hz | 181.25 MHz | 2720 × 1111 |
| 2560 × 1080 | 50 Hz | 150.25 MHz | 2720 × 1106 |
| 2560 × 1080 | 25 Hz | 74.25 MHz | 2720 × 1093 |
| 1920 × 1080 | 144 Hz | 346.25 MHz | 2080 × 1157 |
| 1920 × 1080 | 120 Hz | 297.00 MHz | 2200 × 1125 |
| 1920 × 1080 | 100 Hz | 297.00 MHz | 2640 × 1125 |
| 1920 × 1080 | 60 Hz | 148.50 MHz | 2200 × 1125 |
| 1920 × 1080 | 50 Hz | 148.50 MHz | 2640 × 1125 |
| 1920 × 1080 | 30 Hz | 74.25 MHz | 2200 × 1125 |
| 1920 × 1080 | 25 Hz | 74.25 MHz | 2640 × 1125 |
| 1536 × 960 | 85 Hz | 144.00 MHz | 1696 × 1000 |
| 1280 × 1024 | 60 Hz | 90.75 MHz | 1440 × 1054 |
| 1440 × 900 | 60 Hz | 88.75 MHz | 1600 × 926 |
| 1280 × 960 | 60 Hz | 85.25 MHz | 1440 × 988 |
| 1680 × 720 | 120 Hz | 168.25 MHz | 1840 × 763 |
| 1680 × 720 | 100 Hz | 138.75 MHz | 1840 × 755 |
| 1680 × 720 | 80 Hz | 110.00 MHz | 1840 × 748 |
| 1680 × 720 | 60 Hz | 81.50 MHz | 1840 × 741 |
| 1680 × 720 | 30 Hz | 40.25 MHz | 1840 × 731 |
| 1680 × 720 | 25 Hz | 33.50 MHz | 1840 × 729 |
| 1360 × 768 | 60 Hz | 72.00 MHz | 1520 × 790 |
| 1280 × 768 | 60 Hz | 68.00 MHz | 1440 × 790 |
| 1280 × 720 | 100 Hz | 148.50 MHz | 1980 × 750 |
| 1280 × 720 | 50 Hz | 74.25 MHz | 1980 × 750 |
| 1280 × 720 | 30 Hz | 74.25 MHz | 3300 × 750 |
| 1280 × 720 | 25 Hz | 37.125 MHz | 1980 × 750 |
| 1440 × 576 | 50 Hz | 47.00 MHz | 1600 × 590 |

</div>

> ***Note:***
> - Pixel clocks are the standard `CEA-861` / `CTA-861` dot clocks. Other standard timings at these resolutions are expected to work; for a custom timing, configure the driver with the exact dot clock.
> - 4K60 RGB 8 bpc requires HBR2 / four lanes for bandwidth; lower rate or lane counts cannot carry it (the driver re-trains and warns).
> - 3840×2160 @ 24/25/50 Hz and 1280×720 @ 25 Hz extend the same `CEA-861`/`CTA-861` pixel-clock-tier convention already used above for the other rows of those resolutions.
> - For a detailed list of supported features of the DPRX and DPTX IPs, see the respective IP user guides: [DPRX IP](https://www.microchip.com/en-us/products/fpgas-and-plds/ip-core-tools/displayport-rx) and [DPTX IP](https://www.microchip.com/en-us/products/fpgas-and-plds/ip-core-tools/displayport-tx).

<a name="tested-source-devices"></a>
#### Tested Source Devices

This Design has been interoperability-tested against the source devices and analyzer below, across the lane counts and resolutions listed for each device.

<p align="center"><b>Table 5. Tested Source Devices</b></p>

<div align="center">

| Source Device | Lanes Tested | Resolutions Tested | Color Depth | Color Mode | Audio |
|---|---|---|---:|---|---|
| Unigraf `UCD-500` DP Analyzer | 4, 2, 1 | 1080p60, 4K60, 4K30 | 8 bpc | RGB | Yes |
| Dell® Latitude™ 5430 | 4, 2, 1 | 1080p60, 4K60, 4K30 | 8 bpc | RGB | Yes |
| Google® Pixel 8a | 4, 2 | 1080p60 | 8 bpc | RGB | Yes |
| Apple® iPad Air (4th generation or later) | 4 | 1080p60, 4K60 | 8 bpc | RGB | Yes |
| Apple® iPhone 15 or later | 4 | 1080p60 | 8 bpc | RGB | Yes |
| Dell OptiPlex™ 9020 | 4, 2, 1 | 1080p60, 4K60, 4K30 | 8 bpc | RGB | Yes |
| HP® Elite Tower vPro | 4, 2, 1 | 1080p60, 4K60, 4K30 | 8 bpc | RGB | Yes |
| NVIDIA® Jetson Orin | 4, 2, 1 | 1080p60, 4K60, 4K30 | 8 bpc | RGB | Yes |

</div>

> ***Note:*** Mobile source devices require a USB-C port with DisplayPort Alt Mode video output — Apple iPad Air (4th generation, 2020) and iPhone 15 were the first models in each line to add USB-C, and Google Pixel phones have shipped USB-C since the first generation.

<a name="tested-sink-devices"></a>
#### Tested Sink Devices

This Design has been interoperability-tested against the sink devices and analyzer below, each at 4, 2, and 1 lanes and at 1080p60, 4K60, and 4K30.

<p align="center"><b>Table 6. Tested Sink Devices</b></p>

<div align="center">

| Sink Device | Lanes Tested | Resolutions Tested | Color Depth | Color Mode | Audio | Audio Channels |
|---|---|---|---:|---|---|---:|
| Unigraf `UCD-500` DP Analyzer | 4, 2, 1 | 1080p60, 4K60, 4K30 | 8 bpc | RGB | Yes | 2 |
| MSI MAG 274UPF | 4, 2, 1 | 1080p60, 4K60, 4K30 | 8 bpc | RGB | Yes | 2 |
| BenQ Monitor | 4, 2, 1 | 1080p60, 4K60, 4K30 | 8 bpc | RGB | Yes | 2 |
| LG 24MP400-B | 4, 2, 1 | 1080p60, 4K60, 4K30 | 8 bpc | RGB | Yes | 2 |
| Samsung LC24RG50FQWXXL | 4, 2, 1 | 1080p60, 4K60, 4K30 | 8 bpc | RGB | Yes | 2 |
| ASUS VG28UQL1A | 4, 2, 1 | 1080p60, 4K60, 4K30 | 8 bpc | RGB | Yes | 2 |
| Philips 245C7QJSB | 4, 2, 1 | 1080p60, 4K60, 4K30 | 8 bpc | RGB | Yes | 2 |
| LG 27UL500-W | 4, 2, 1 | 1080p60, 4K60, 4K30 | 8 bpc | RGB | Yes | 2 |

</div>

<a name="design-resource-utilization"></a>
## Design Resource Utilization

The following table lists the implementation resource utilization for the MPF300T-1FCG1152 design. These values might vary slightly for different Libero SoC runs, settings, constraints, and seed values.

<p align="center"><b>Table 7. Resource Utilization</b></p>

<div align="center">

| Resource | Used | Available | Utilization |
|---|---:|---:|---:|
| Fabric 4LUT | 82,015 | 299,544 | 27.38% |
| Fabric DFF | 44,048 | 299,544 | 14.71% |
| User I/O | 19 | 512 | 3.71% |
| µSRAM | 113 | 2,772 | 4.08% |
| LSRAM | 79 | 952 | 8.30% |
| Math Blocks | 0 | 924 | 0.00% |
| H-Chip Globals | 13 | 48 | 27.08% |
| Local Globals | 8 | 1,008 | 0.79% |
| PLL | 4 | 8 | 50.00% |
| DRI | 1 | 1 | 100.00% |
| Transceiver Lanes | 4 | 16 | 25.00% |
| TX PLL | 1 | 11 | 9.09% |

</div>

The following table breaks the overall utilization down by top-level SmartDesign instance, aggregated from the Libero compile netlist hierarchy report.

<p align="center"><b>Table 8. Per-Module Resource Utilization</b></p>

<div align="center">

| Module (Instance) | 4LUT (Fabric + Interface) | DFF (Fabric + Interface) | µSRAM (64×12) | LSRAM (20K) |
|---|---:|---:|---:|---:|
| `DISPLAY_PORT_RX_TOP_0` — DisplayPort receiver, CorePCS, retimer | 43,043 | 21,746 | 44 | 33 |
| `DISPLAY_PORT_TX_TOP_0` — DisplayPort transmitter, link training, audio | 26,508 | 16,693 | 32 | 12 |
| `PROC_SUBSYSTEM_0` — Mi-V RV32, SRAM, UART, GPIO, I²C, bridges | 12,092 | 5,282 | 37 | 34 |
| `PF_XCVR_ERM_C2_0` — shared DP RX/TX transceiver quad (4 lanes) | 370 | 278 | 0 | 0 |
| `clocks_resets_0` — static clock generators and CoreReset instances | 1 | 49 | 0 | 0 |
| `PF_CCC_C3_0` — dynamic pixel-clock CCC | 0 | 0 | 0 | 0 |
| Top-level glue and board I/O | 1 | 0 | 0 | 0 |
| **Total** | **82,015** | **44,048** | **113** | **79** |

</div>

> ***Note:*** The module totals sum to the same 4LUT, DFF, µSRAM, and LSRAM figures reported in [Table 7](#design-resource-utilization). `PROC_SUBSYSTEM_0` includes the AXI4/AHB/APB bridge fabric between the Mi-V processor and the DisplayPort IP register interfaces.

<a name="design-description"></a>
## Design Description

The DisplayPort passthrough design uses a single top-level Libero SmartDesign hierarchy. The project requires the Video and Imaging Kit to be programmed with the supplied job file before running the hardware demonstration.

The following figure shows the Libero SoC implementation of the top-level SmartDesign, with the shared transceiver quad (`PF_XCVR_ERM_C2_0`), the receiver and transmitter cores, the dynamic pixel-clock CCC and DRI bridge, the clocks-and-resets block, and the Mi-V processor subsystem wired together.

<div align="center">

<img src="Images/Libero-SmartDesign-Top-Level.png" width="60%">

</div>

<p align="center"><b>Figure 4. Libero SoC Top-Level SmartDesign Implementation</b></p>

<a name="hardware-implementation"></a>
### Hardware Implementation

The following are the principal SmartDesign modules of the passthrough design:

- Clocks and Resets module
- DisplayPort Receiver module
- DisplayPort Transmitter module
- Mi-V Processor Subsystem
- PolarFire Dynamic Reconfiguration Interface
- PolarFire Transceiver and TX PLL resources

<a name="clock-architecture"></a>
#### Clock Architecture

The following block diagram shows the clock architecture of the DisplayPort passthrough design.

<br>
<div align="center">

<img src="Images/Clock-Architecture.svg" width="70%">

</div>

<p align="center"><b>Figure 5. Clock Architecture</b></p>

The following table shows the principal clock domains in the design:

<p align="center"><b>Table 9. Clock Domain Signals</b></p>

<div align="center">

| Clock Name | Clock Source | Clock Frequency | Purpose |
|---|---|---:|---|
| `CLK_50` | Board oscillator | 50 MHz | Reference for control and AUX clock generation |
| `XCVR_CNTL_CLK_0` | `ccc100m` | 40 MHz | PolarFire transceiver control clock |
| `AUX_CLK_0` | `ccc100m` | 100 MHz | DisplayPort AUX-channel processing |
| `CLK_IN` | Board oscillator | 27 MHz | Reference for base video and Mi-V peripheral clocks |
| `VIDEO_CLK` | `PF_CCC_C0` | 148.5 MHz | Base video clock domain |
| `PCLK_0` | `PF_CCC_C0` | 50.00 MHz | Mi-V processor and APB peripheral clock |
| RX Recovered Clock | `PF_XCVR_ERM_C2` | Link-rate dependent | DisplayPort receiver PCS and stream recovery |
| Dynamic Pixel Clock | `PF_CCC_C3` | Source-mode dependent | Retimed video and output timing |

</div>

> ***Note:*** `PCLK_0` is generated by requesting 50 MHz from `PF_CCC_C0`; PolarFire cannot
> hit that value exactly from its reference and the design selects the CCC's "Actual Higher"
> output, **51.652 MHz**. The Mi-V firmware uses the real 51.652 MHz value
> (not the nominal 50 MHz request) to derive UART baud and firmware delay timing.

<a name="reset-architecture"></a>
#### Reset Architecture

The following block diagram shows the reset architecture of the passthrough design.

<br>
<div align="center">

<img src="Images/Reset-Architecture.svg" width="70%">

</div>

<p align="center"><b>Figure 6. Reset Architecture</b></p>

The reset integration uses PLL-lock and device-initialization status as inputs to the CoreReset instances. `PF_INIT_MONITOR` emits `XCVR_INIT_DONE`, which is routed to the DisplayPort transceiver reset pins. The figure shows the relevant reset nets at the top-level integration; it does not claim a universal release-order guarantee for every vendor-IP subdomain.

<p align="center"><b>Table 10. Reset Signals</b></p>

<div align="center">

| Reset Source or Domain | Operation |
|---|---|
| `PF_INIT_MONITOR` | Controls device initialization sequencing and releases logic after FPGA initialization is complete. |
| PLL and CCC Lock Signals | Feed the reset-generation logic. `PIX_PLL_LOCK` and the CCC lock signals are used by the corresponding CoreReset instances. |
| `DEVICE_INIT_DONE` | Is ANDed with the relevant CCC lock before generation of `FABRIC_RESET_N_2`. |
| `XCVR_INIT_DONE` | Is emitted by `PF_INIT_MONITOR` and drives the DisplayPort transceiver reset pins. |
| DisplayPort RX Reset | Uses `FABRIC_RESET_N_2` and `FABRIC_RESET_retimer`. |
| DisplayPort TX Reset | Uses `FABRIC_RESET_N_1` for the TX link reset and `FABRIC_RESET_N_2` for auxiliary/control-side resets. |
| Mi-V / APB Reset | Uses `FABRIC_RESET_N_2` for the processor-subsystem reset connection. |

</div>

<a name="transceiver-and-ip-configuration"></a>
#### Transceiver and IP Configuration

The DisplayPort receiver and transmitter share a single four-lane PolarFire transceiver quad (`PF_XCVR_ERM_C2`), configured in **Tx and Rx Independent Mode**: the receiver owns the deserializer (DES) half of the quad and the transmitter owns the serializer (SER) half, of the same four physical lanes.

- **Receiver (DES) side**: The receiver-side driver owns the `DES_*` registers and the shared quad TX PLL, setting the link rate to match the upstream source's negotiated rate.
- **Transmitter (SER) side**: The transmitter-side driver writes only the `SER_RSTPD`, `SER_CLK_CTRL`, and `SER_DRV_*` registers over the Dynamic Reconfiguration Interface (DRI) and must never write a `DES_*` register or assert `DES_RSTPD` — doing so would reset the receiver's already-locked recovered clock. This SER-only discipline is enforced throughout the driver.
- **Link training PHY levels**: Voltage swing (0–3) and pre-emphasis (0–3) combinations are applied from a lookup table that programs the per-lane driver data control, control-select, and control registers, replacing a large conditional chain with a single table lookup during Clock Recovery and Channel Equalization.
- **Supported link parameters**: Up to four lanes at RBR (1.62 Gbps), HBR (2.7 Gbps), or HBR2 (5.4 Gbps) per lane, negotiated down to `MIN(user ceiling, sink capability, RX-locked source rate)`.
- **Dynamic Reconfiguration Interface**: `PF_DRI_C0` provides the APB-to-DRI bridge used both for the dynamic pixel-clock CCC (`PF_CCC_C3`) and for the transmitter's SER-half PHY updates, so both the video-clock path and the link-training PHY path are runtime-reconfigurable without a bitstream rebuild.

##### XCVR Configuration

<div align="center">

<img src="Images/XCVR-Configurator.png" width="55%">

</div>

<p align="center"><b>Figure 7. PF_XCVR_ERM_C2 Configurator Window</b></p>

Key configuration details for the shared transceiver quad:

- **Transceiver mode**: Tx and Rx (Independent), 4 lanes, with enhanced receiver management enabled and receiver calibration set to None (CDR).
- **PMA settings**: TX and RX data rate both 5400 Mbps (HBR2); TX PLL bit clock frequency 2700 MHz; RX CDR lock mode "Lock to data" with a dedicated 135.0 MHz reference clock source.
- **PCS settings**: TX and RX PCS-Fabric interface width 40 bits; TX and RX FPGA interface frequency 135 MHz;.

##### DisplayPort Receiver (Rx) Configuration

<div align="center">

<img src="Images/DP-RX-Configurator.png" width="55%">

</div>

<p align="center"><b>Figure 8. DisplayPort Rx Configurator Window</b></p>

The DisplayPort Rx core (`Microchip:SolutionCore:dp_receiver`) is configured for 4 lanes, a 1024-entry line buffer depth, HDCP disabled, an AXI4 audio stream interface, and the video retimer enabled. The symbol view shows the per-lane recovered clocks (`LANE0-3_RXCLK_I`), the DPCD/AUX APB slave interface, and the 192-bit `PIXEL_DATA_O` bus exported to fabric.

##### DisplayPort Transmitter (Tx) Configuration

<div align="center">

<img src="Images/DP-TX-Configurator.png" width="55%">

</div>

<p align="center"><b>Figure 9. DisplayPort Tx Configurator Window</b></p>

The DisplayPort Tx core (`Microchip:SolutionCore:dp_transmitter`) is configured for 4 pixels and 4 lanes, 8 bits per component, Audio SDP compiled in with a stereo default channel count, input timing measurement compiled in, and native pixel ingress. The symbol view shows the 96-bit `PIXEL_DATA_I` video input and the `AUX_RX_IO_I` / `AUX_TX_EN_O` / `AUX_TX_IO_O` AUX signals used for the independent downstream AUX channel described above.

<a name="displayport-passthrough-pipeline-architecture"></a>
#### DisplayPort Passthrough Pipeline Architecture

<div align="center">

<img src="Images/DP-Passthrough-Pipeline-Architecture.svg" width="70%">

</div>

<p align="center"><b>Figure 10. DisplayPort Passthrough AUX and Data-Plane Architecture</b></p>

The receiver and transmitter run **independent** AUX/HPD channels — the receiver negotiates DPCD capabilities and hot-plug state with the upstream source, and the transmitter separately negotiates with the downstream sink — while only the recovered RGB video, timing, M/N metadata, and audio cross between them through FPGA fabric (see DisplayPort Receiver Module and DisplayPort Transmitter Module for the fabric-level signal set). The Mi-V firmware is what ties the two independent AUX loops into one coherent link:

- **RX-First Bring-Up**: The firmware initializes the receiver sink and DPCD capability registers first, then polls received MSA validity. Only after two consecutive ready polls does it allow the transmitter to start — a "software HPD pulse" that starts downstream link training.
- **RX-to-TX Rate Mirror**: The firmware sets the transmitter's desired link rate from the RX-locked source rate (clamped to the downstream sink's capability) rather than a fixed ceiling, so a source that only trains at RBR or HBR still produces a correctly matched downstream link.
- **Dynamic Pixel-Clock Regeneration**: The receiver's recovered M/N values are used to program the dynamic CCC (`PF_CCC_C3`) through `PF_DRI_C0` — a coarse pre-lock followed by a closed-loop FRACIN trim servo — before and during video streaming, so the retimed pixel clock tracks the source.
- **Audio M/N Pass-Through**: The receiver's recovered Maud/Naud values are forwarded to the transmitter so the regenerated audio clock tracks the source's audio clock exactly, falling back to a locally computed Maud if the upstream and downstream link rates differ.
- **Source-Change Following**: With `g_MEAS_EN` enabled, the firmware differentiates a normal MSA/timing change (reprogram the TX MSA/video path in place) from a receiver link-rate change or insufficient downstream bandwidth (which triggers full transmitter re-initialization and retraining).

<a name="displayport-receiver-module"></a>
#### DisplayPort Receiver Module

The DisplayPort receiver path uses four lanes of `PF_XCVR_ERM_C2`. `DISPLAY_PORT_RX_TOP` combines the DisplayPort receiver IP, CorePCS decode functions, lane handling, AUX interface, DPCD capability storage, and a pixel retimer.

The receiver is configured for up to four DisplayPort lanes, a 1,024-entry retimer line buffer, and DisplayPort audio AXI4-Stream output. HDCP is disabled. The receiver exports red, green, and blue pixel buses that are combined into a 96-bit, four-pixels-per-clock RGB stream at the top level.

<a name="displayport-transmitter-module"></a>
#### DisplayPort Transmitter Module

`DISPLAY_PORT_TX_TOP` accepts the recovered RGB video and DisplayPort audio. The Mi-V firmware configures downstream AUX communication, sink capability discovery, link training, Main Stream Attributes, and dynamic pixel-clock behavior. The transmitter uses the four TX directions of `PF_XCVR_ERM_C2` for the downstream DisplayPort main link.

<a name="mi-v-processor-module"></a>
#### Mi-V Processor Module

`PROC_SUBSYSTEM` contains the Mi-V RV32 processor, on-chip SRAM, CoreUARTapb, CoreGPIO, CoreI2C, APB/AHB bridges, JTAG debug, and PolarFire system-services support.

The processor initializes the DisplayPort receiver as the upstream-facing sink, waits for valid received timing, configures the dynamic pixel clock through `PF_DRI_C0`, and brings up the DisplayPort transmitter. DisplayPort RX and TX events are connected to local processor interrupt inputs. Video pixels do not pass through the processor.

<a name="design-memory-map"></a>
#### Design Memory Map

The following figure shows the principal memory-mapped regions used by the Mi-V firmware.

<div align="center">

<img src="Images/Memory-Map.svg" width="70%">

</div>

<p align="center"><b>Figure 11. Key Mi-V Address Map</b></p>

<p align="center"><b>Table 11. Memory-Mapped Peripherals</b></p>

<div align="center">

| Address | Peripheral | Function |
|---:|---|---|
| `0x80000000` | On-chip SRAM (64 KiB) | Mi-V firmware and data |
| `0x70000000` | CoreUARTapb | UART diagnostics |
| `0x70001000` | DisplayPort TX IP | TX configuration, AUX, training, video, and audio registers |
| `0x70002000` | PolarFire System Services | Device system-services interface |
| `0x70003000` | DisplayPort RX IP | RX configuration, AUX, DPCD, MSA, audio, and status registers |
| `0x70005000` | CoreGPIO | Board status outputs |
| `0xA0000000` | PolarFire DRI Window | Dynamic CCC and transceiver configuration |

</div>

<a name="software-implementation"></a>
### Software Implementation

The Mi-V firmware implements the DisplayPort RX-to-DisplayPort TX control path on the Mi-V processor subsystem, using local MSYS interrupts for the RX AUX and TX event lines. The driver initializes the receiver capabilities, services AUX requests, brings up the receiver before the transmitter, regenerates the recovered pixel clock on the dynamic CCC, discovers the downstream sink, trains the DisplayPort transmitter, and follows source link and timing changes.

<a name="mi-v-firmware-architecture"></a>
#### Mi-V Firmware Architecture

The following diagram illustrates the firmware runtime flow.

<div align="center">

<img src="Images/Mi-V-Firmware-Architecture.svg" width="70%">

</div>

<p align="center"><b>Figure 12. Mi-V Firmware Architecture</b></p>

The firmware starts the DisplayPort receiver before the transmitter. After two ready polls report valid received MSA geometry, the firmware configures the source-dependent pixel clock and begins downstream DisplayPort link training. During steady-state operation, the firmware services RX and TX interrupts, source timing changes, DP audio measurements, HPD events, and UART diagnostics. Normal MSA/timing changes reprogram the TX MSA/video path; a receiver link-rate change or insufficient downstream bandwidth can trigger downstream transmitter reinitialization and retraining.


</div>

<a name="appendix-a-running-the-tcl-script"></a>
## Appendix A: Running the Tcl Script

Tcl scripts are provided in the [`hw/`](hw/) folder to regenerate the Libero project for the DisplayPort passthrough reference design.

To run the Tcl flow, perform the following steps:

1. Launch **Libero® SoC** software.
2. Click **Project** &gt; **Execute Script**.
3. Browse to the [`hw/`](hw/) folder in this repository and select `script.tcl`.
4. Click **Run**.

After successful execution, the Libero project is created inside the [`hw/`](hw/) directory.

The full Tcl folder structure and a per-file description are documented in [`hw/README.md`](hw/README.md). IP-core versions are declared in one place, [`hw/common/common.tcl`](hw/common/common.tcl); the validated Libero SoC version and the complete core version list for each release are in that release's notes on the [GitHub Releases](https://github.com/microchip-fpga-solutions/mpf300-video-kit-dprx-dptx/releases) page. For Tcl command syntax, see the [*Libero SoC Tcl Command Reference Guide*](https://coredocs.s3.amazonaws.com/Libero/2025_1/Tool/libero_soc_tcl_cmd_ref_ug.pdf).

<a name="appendix-b-programming-with-flashpro-express"></a>
## Appendix B: Programming with FlashPro Express

This appendix describes how to program the PolarFire device with the `dprx_dptx_passthrough.job` file using FlashPro Express.

To program the device, perform the following steps:

1. Extract the programming `.job` file (`dprx_dptx_passthrough.job`) from the packaged archive `mpf300-video-kit-dprx-dptx_vxxxx.x_Job_Hex.zip` downloaded from the [GitHub Releases](https://github.com/microchip-fpga-solutions/mpf300-video-kit-dprx-dptx/releases) page. The same archive also contains the firmware `.hex` file (`dprx_dptx_passthrough.hex`) already baked into this `.job` file — it does not need to be programmed separately.
2. Connect the USB cable at the `J12` port on the PolarFire Video and Imaging Kit board to the host PC.
3. After connecting the power adapter to the board at `J20`, switch on the board's power supply using the `SW4` switch. The host PC should detect the USB UART chip; confirm the detection in **Device Manager** on the host PC.
4. On the host PC, from the Windows **Start** menu, launch the **FlashPro Express** software.
5. To create a new job project, on the **Task Bar** click **New** (or **Project**) and select **New Job Project**.
6. In the **Create New Job Project** dialog box, enter the following:
   - In **Import FlashPro Express job file**, click **Browse** and navigate to the job file extracted in step 1, then select it.
   - In **FlashPro Express job project location**, click **Browse** and navigate to the location where you want to save the project.
7. Click **OK**. The required programming file is selected and ready to be programmed onto the device.
8. The FlashPro Express window appears. Confirm that a programmer number appears in the **Programmer** field. If it does not, confirm the board connections and click **Refresh/Rescan Programmers**.
9. To program the device, click **RUN**. When the device is programmed successfully, a **RUN PASSED** status is displayed.
10. Close **FlashPro Express**, or in the **Project** tab click **Exit**. The PolarFire device is now programmed — connect the DisplayPort source before continuing.

For detailed programming information, see the [FlashPro Express User Guide](https://ww1.microchip.com/downloads/aemDocuments/documents/FPGA/swdocs/libero/flashpro_express_ug_2025_1.pdf).

<a name="appendix-c-mi-v-firmware-configuration-hex-generation-and-memory-initialization"></a>
## Appendix C: Mi-V Firmware Configuration, HEX Generation, and Memory Initialization

<a name="mi-v-firmware-configuration"></a>
### Mi-V Firmware Configuration

The design uses a Mi-V RV32 soft processor rather than a hard Microprocessor Subsystem. The processor firmware is stored in initialized on-chip SRAM and uses local processor interrupts for DisplayPort receiver and transmitter events. The software must preserve the hardware memory map, DRI interface, UART base address, and retimer-control interface expected by the FPGA design.

The firmware uses the Mi-V processor subsystem and a RISC-V Cross GCC build environment. The application is a DisplayPort control-plane driver for the RX-to-TX passthrough.

<a name="hex-file"></a>
### HEX File

`dprx_dptx_passthrough.hex` is the firmware initialization file included with the FPGA project. Libero incorporates the selected HEX file into FPGA programming data when the design is rebuilt.

If you are not rebuilding the design, the same `dprx_dptx_passthrough.hex` is also packaged together with `dprx_dptx_passthrough.job` in the `mpf300-video-kit-dprx-dptx_vxxxx.x_Job_Hex.zip` archive on the [GitHub Releases](https://github.com/microchip-fpga-solutions/mpf300-video-kit-dprx-dptx/releases) page — the firmware is already programmed into the device as part of the `.job` file, so the HEX file is provided only for reference.

<a name="updating-the-firmware-image"></a>
### Updating the Firmware Image

To update the firmware image:

1. Build the intended Mi-V firmware application with the configured linker memory map.
2. Generate a Libero-compatible Intel HEX file.
3. Update the SRAM memory-initialization file in the Libero project.
4. Regenerate the affected SmartDesign component if prompted.
5. Re-run synthesis, compile, place and route, timing verification, FPGA array-data generation, and bitstream generation.
6. Export a new FlashPro Express job that contains the updated firmware image.
7. Program the board and verify receiver initialization, pixel-clock configuration, and DisplayPort link training through the UART output.

> ***Note:*** Keep the FPGA programming job and the Mi-V firmware HEX file from the same release together. Regenerate the job after every firmware update.

<a name="appendix-d-troubleshooting-guide"></a>
## Appendix D: Troubleshooting Guide

This appendix lists common issues seen while bringing up the DisplayPort passthrough demo, the UART message associated with each condition, and how to resolve them. Messages are quoted as they appear on the diagnostic UART console.

<a name="link-training-issues"></a>
### Link Training Issues

<p align="center"><b>Table 13. Link Training Issues</b></p>

<div align="center">

| Symptom | Likely Cause | Fix |
|---|---|---|
| UART never prints `[ORCH] RX ready -> starting TX (software HPD pulse)`; downstream link training never starts | The receiver has not yet observed two consecutive ready polls of valid received MSA, so the firmware never issues the software HPD pulse that starts downstream training (see [RX-First Bring-Up](#displayport-passthrough-pipeline-architecture)). | Confirm the DisplayPort source is connected to DP RX, powered, and actively outputting video rather than just link-trained with a blanked stream. Look for `[DP] RX sink initialized` in the UART log as the first checkpoint; if that never appears, check the upstream cable and source before looking at the downstream link. |
| No downstream video; UART shows `[DP] *** Link training FAILED — link is down ***` | Clock Recovery (CR) or Channel Equalization (EQ) was exhausted at every link rate/lane count the firmware tried (training fell back until no configuration remained). | Check the UART log for the sequence of `[DP] Falling back to:` messages leading up to the failure. If it fell back to RBR / 1 lane and still failed, verify the sink is a genuine DisplayPort input (not a passive DP++/adapter) and that the cable supports the required rate. Video is intentionally not started after a training failure, to avoid emitting corrupt frames. |
| UART repeats `[DP] CR phase exhausted, dropping link config` followed by `[DP] Falling back to: <rate>/<lanes>` | The sink could not achieve Clock Recovery at the attempted rate/lane combination. | This is the normal fallback path — training should complete at the next lower configuration. If it keeps falling back to RBR / 1 lane, check the cable quality, length, and connector seating. |
| UART shows `[DP] EQ phase exhausted (CR lost), dropping link config` | Clock Recovery was lost partway through Channel Equalization (marginal signal integrity). | Re-seat the cable and connectors. The design automatically retries at a lower link configuration. |
| UART repeats `[DP] CR mismatch, restart LT` then `[DP] CR retry max reached` | The sink reported inconsistent per-lane voltage-swing status during training. | Usually transient. If persistent, try a different sink or cable — training continues after the retry budget is exhausted rather than deadlocking. |
| Video drops shortly after training; UART shows `[MEAS] WARNING: link bandwidth insufficient for mode after retrain; best-effort video` | The source's resolution/frame-rate needs more bandwidth than the currently trained link rate/lane count provides. | The firmware retrains at a higher configuration automatically if the sink supports it. If the sink is rate/lane-limited, reduce the source resolution or frame rate to one in [Table 4](#tested-configurations). |

</div>

<a name="video-and-pixel-clock-issues"></a>
### Video and Pixel-Clock Issues

<p align="center"><b>Table 14. Video and Pixel-Clock Issues</b></p>

<div align="center">

| Symptom | Likely Cause | Fix |
|---|---|---|
| Garbage or randomly-colored pixels with stable geometry, following a source resolution/frame-rate change | The RX video retimer's read/write phase was disturbed by the pixel-clock re-lock during reconfiguration. | The design recovers automatically — the RX retimer resets itself in hardware on a detected resolution change, and the next source mode change re-establishes correct phase within a few frames. A power cycle is not required; if the condition persists across a subsequent mode change, check the source/cable. |
| UART repeats `[PIXCLK] gate rejected (period glitch); \|err_ticks\| = ` | The genlock period servo saw a sample outside its sanity range (a dropped/extra frame or a transient glitch) and skipped correcting on it, rather than moving the clock on bad data. | Normal protective behavior — the message is rate-limited and the servo continues on the next valid sample. Persistent repetition alongside visible scroll/drift suggests investigating the source's frame-timing stability. |
| UART shows `[PIXCLK] !! NO SOLUTION (M/N or f_ref out of range) -> keeping current clock` | The receiver's recovered M/N or reference frequency briefly falls outside the dynamic CCC's valid VCO/divider range. | Usually transient during a resolution change; the design keeps the previous pixel clock until a valid M/N is available. If persistent, confirm the source is generating one of the modes in [Table 4](#tested-configurations). |
| UART shows `[PIXCLK] !! APPLY FAILED` | The DRI write that programs the dynamic CCC did not complete. | Power-cycle and reprogram the board. If it recurs, confirm `PF_DRI_C0` and `PF_CCC_C3` are both present and correctly connected in the Libero design. |
| UART shows `[PIXCLK] PI: lost lock (\|err\|>DROP) -> re-arm coarse` or `video stalled (seq frozen) -> re-arm coarse` | A source rate/resolution change moved the pixel frequency beyond the fine-trim servo's range, or the source stopped producing active video. | Normal recovery path — the coarse M/N pre-lock re-acquires automatically. If video never returns, confirm the source is actively outputting video. |

</div>

<a name="uart-diagnostic-messages"></a>
### UART Diagnostic Messages

<p align="center"><b>Table 15. UART Diagnostic Messages</b></p>

<div align="center">

| Message | Meaning |
|---|---|
| `[DP] RX sink initialized` | Receiver DPCD/capability registers are configured; the receiver is ready to accept AUX transactions and training from the upstream source. |
| `[ORCH] RX ready -> starting TX (software HPD pulse)` | Two consecutive ready polls of valid received MSA were observed; the firmware starts the downstream transmitter. |
| `[DP] Negotiated link: <rate> / <lanes>` | Result of downstream link negotiation — the RX-mirrored source rate, clamped to the sink's advertised capability. |
| `[DP] Link training complete` / `Link training FAILED` | Downstream link training outcome. Video is started only on success. |
| `[DP] HPD connected` / `disconnected` / `HPD IRQ event` | Downstream sink hot-plug-detect state changes reported by the transmitter. |
| `[RXFOLLOW] RX link rate changed -> re-train TX to mirror` | The upstream source changed its trained link rate; the firmware retrains the downstream link to match. |
| `[RXFOLLOW] source mode change -> re-program TX MSA` | A resolution or frame-rate change was detected; video timing is reprogrammed in place, without a full retrain. |
| `[PIXCLK] genlock ENABLED - coarse pre-lock + glitchless FRACIN trim` | Reports the compiled pixel-clock regeneration mode at boot. |
| `[PIXCLK] coarse applied OK (genlock trim now active)` | The coarse M/N pre-lock succeeded and the fine FRACIN trim servo has taken over. |
| `[DP] Init complete` | Downstream AUX/HPD timing is configured and the interrupt-driven link-training state machine has been started. |
| `[DP] Sink TPS3 supported` / `Sink TPS3 not supported` | Capability the downstream sink advertised for Training Pattern 3 (Channel Equalization). |
| `[DP] Sink enhanced framing supported` / `NOT supported` | Capability the downstream sink advertised for enhanced framing symbol sequences. |
| `[DP] Measurement disabled (g_MEAS_EN=0)` | Reported at boot: the compiled firmware image does not include input-timing auto-detection, so video timing stays fixed at the compiled-in fallback. |
| `[MEAS] apply hactive/vactive/frate_mHz/pclk_kHz` | The detected input timing values the firmware is about to apply to the downstream video path. |
| `[MEAS] match = CEA table (by frame rate)` / `match = CVT-RB synth (measured pclk)` | How the detected input timing was resolved to a known video mode. |
| `[MEAS] mode exceeds link BW, re-training from max; pclk_kHz = ` | The newly detected source mode needs more bandwidth than the currently trained link provides; the firmware re-trains at its maximum configuration to try to accommodate it. |
| `[MEAS] rejected implausibly-low pclk (meter 30x-low bug) — keeping MSA` | A known measurement-hardware glitch (an implausibly low pixel clock reading) was filtered out; the current video timing is left unchanged. |
| `[AUDIO] RX raw Maud/Naud`, `RX->TX M/N applied`, `RX->TX Maud/Naud passthrough` | The receiver's recovered audio clock ratio (Maud/Naud) being forwarded to the transmitter so the regenerated audio clock tracks the source. |
| `[REARM] VIDEO_EN dropped -> TX frame-boundary will re-learn` | On a live source resolution/rate change, the transmitter briefly disables video output so its frame-boundary logic re-synchronizes to the new timing before video resumes. |
| `[PIXCLK] genlock period servo ENGAGED (dual-vsync, target err=0)` | The fine closed-loop frequency servo has taken over from the coarse lock and is now nulling the residual pixel-clock error. |
| `[PIXCLK] PI ENGAGED (absolute-fill hold; freq servo handed off)` | The genlock has handed off to the absolute-fill position servo, which holds the retimer FIFO fill at its steady-state setpoint. |
| `[PIXCLK] SYNC backstop: fill near rail -> fill-PI engaged (coarse off)` | The retimer FIFO fill approached empty/full while in synchronous-clock mode; the fill-position servo engaged directly as a backstop. |
| `[PHY] update_speed: SER-only re-lock (RX owns shared TXPLL)` | Confirms the TX PHY re-lock touched only the transmit (serializer) half of the shared transceiver quad, leaving the receiver's recovered clock undisturbed. Printed on every downstream link (re)training pass. |
| `[RXFOLLOW] mode exceeds link BW - re-training from max` | A live source resolution/rate change needs more bandwidth than the currently trained downstream link provides; the firmware re-trains at its maximum configuration. |
| `[RXFOLLOW] WARNING: link BW insufficient after retrain; best-effort` | Even the maximum link configuration cannot carry the new source mode; video continues on a best-effort basis. Reduce the source resolution/frame-rate to one in [Table 4](#tested-configurations). |
| `[VIDEO] MSA: SOURCE geom + GENLOCK C3 clock` | Normal steady-state video timing: the transmitted pixel clock is derived from the locked pixel-clock genlock beat. |
| `[VIDEO] MSA: SOURCE passthrough (no genlock lock)` | Fallback video timing: the genlock has not locked yet, so the transmitted pixel clock is derived directly from the source's M/N instead. |
| `[VIDEO] MSA from static globals (src MSA invalid)` | Fallback video timing: the receiver has not presented valid MSA yet, so the transmitter uses its compiled-in fallback geometry. |

</div>

<a name="serial-and-uart-issues"></a>
### Serial and UART Issues

<p align="center"><b>Table 16. Serial and UART Issues</b></p>

<div align="center">

| Symptom | Likely Cause | Fix |
|---|---|---|
| No COM port appears on the host PC | UART/USB adapter not connected, or its driver not installed | Reconnect the UART cable or adapter; install the vendor USB-to-UART driver if the host does not detect it. |
| COM port present but no output | Wrong port selected, or terminal not configured for 115200 8N1 | In PuTTY/TeraTerm/Minicom, select the correct port and set baud = 115200, data = 8 bits, parity = none, stop = 1 bit, flow control = none. |
| UART shows garbled characters | Baud-rate mismatch | Confirm the terminal is set to exactly 115200 baud. |
| No boot banner at startup | Firmware not programmed, or UART logging compiled out | Reprogram the board; confirm UART diagnostic logging is enabled in the built firmware image. |

</div>

<a name="glossary"></a>
## Glossary

The following table lists terms and definitions used in this document.

<p align="center"><b>Table 17. Terms and Definitions</b></p>

<div align="center">

| Term | Definition |
|---|---|
| **APB** | Advanced Peripheral Bus |
| **AUX** | DisplayPort auxiliary channel used for link management, DPCD, and EDID traffic |
| **CCC** | Clock Conditioning Circuit |
| **DPCD** | DisplayPort Configuration Data |
| **DRI** | Dynamic Reconfiguration Interface |
| **EDID** | Extended Display Identification Data |
| **FPGA** | Field-Programmable Gate Array |
| **HDCP** | High-bandwidth Digital Content Protection |
| **HPD** | Hot-Plug Detect |
| **LSRAM** | Large SRAM block in the PolarFire fabric |
| **MSA** | DisplayPort Main Stream Attributes |
| **M/N** | DisplayPort clock ratio used to communicate pixel timing |
| **PCS** | Physical Coding Sublayer |
| **UART** | Universal Asynchronous Receiver/Transmitter |
| **XCVR** | High-speed serial transceiver |

</div>
