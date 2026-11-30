# PolarFire® FPGA DisplayPort-to-DisplayPort + HDMI Passthrough Reference Design

<a name="introduction"></a>
## Introduction

This repository contains a PolarFire® FPGA DisplayPort-to-DisplayPort + HDMI passthrough reference design built on Microchip's PolarFire® Video Kit. The design passes a DisplayPort stream through to a downstream DisplayPort sink and performs DisplayPort-to-HDMI protocol conversion to a downstream HDMI sink at the same time, utilizing the energy-efficient and reliable MPF300T PolarFire Field Programmable Gate Array (FPGA).

The solution supports **DisplayPort-to-DisplayPort passthrough** and **DisplayPort-to-HDMI protocol conversion**, with DisplayPort link rates from RBR (1.62 Gbps) up to HBR2 (5.4 Gbps) across up to four lanes, ensuring compatibility with a wide range of DisplayPort source and sink devices. Its fabric-resident architecture, without any external buffers in the pixel path, delivers low-latency, glitch-free video suitable for interoperability bring-up of both DisplayPort-to-DisplayPort passthrough and DisplayPort-to-HDMI protocol conversion and as a starting point for custom designs. By leveraging Microchip's PolarFire transceivers, DisplayPort Rx IP, DisplayPort Tx IP, HDMI TX solution core, and a Mi-V RV32 soft processor, this reference design provides a complete, working example of a single DisplayPort receiver driving both a DisplayPort transmitter and an HDMI transmitter on PolarFire.

This repository describes the implementation of two video paths on the PolarFire FPGA — DisplayPort-to-DisplayPort and DisplayPort-to-HDMI passthrough — with the following functions:

- **Dynamic Resolution Adaptation and Real-Time Retransmission**
  - **DisplayPort-to-DisplayPort passthrough**: Automatically detects and adapts to the upstream DisplayPort source's link rate (RBR, HBR, HBR2), lane count, resolution, and refresh rate, dynamically reconfiguring in real time to deliver seamless video and audio on the downstream DisplayPort sink without manual intervention or system reset.
  - **DisplayPort-to-HDMI protocol conversion**: Automatically detects and adapts to the DisplayPort source's resolution and refresh rate, dynamically reconfiguring the HDMI serializer in real time to deliver seamless video and audio on the HDMI sink without manual intervention or system reset.
- **Plug-and-Play Operation**: Users can connect DisplayPort sources and sinks with varying capabilities, including USB Type-C DP Alt Mode sources, and the design automatically trains both links and drives the HDMI output without requiring configuration changes.
- **Monitoring and Diagnostics**: UART messages report link training progress, hot-plug events, pixel-clock state, and HDMI bring-up state, including detection of training failures and insufficient link bandwidth — see [Appendix D: Troubleshooting Guide](#appendix-d-troubleshooting-guide).

## Table of Contents

- [Introduction](#introduction)
- [Features](#features)
- [Tested Configurations](#tested-configurations)
- [Tested Devices](#tested-devices)
- [Demo Requirements](#demo-requirements)
- [Demo Prerequisites](#demo-prerequisites)
- [Demo Setup](#demo-setup)
  - [Setting Up the Hardware](#setting-up-the-hardware)
  - [(Optional) Setting up the Serial Terminal](#software-setup)
- [Running the Demo](#running-the-demo)
- [Design Resource Utilization](#design-resource-utilization)
- [Design Overview](#design-overview)
  - [Data Path](#data-path)
  - [Libero Design Implementation](#libero-design-implementation)
  - [Transceiver and IP Configuration](#transceiver-and-ip-configuration)
  - [Clock Architecture](#clock-architecture)
  - [Reset Architecture](#reset-architecture)
  - [Software Implementation](#software-implementation)

- [Appendix A: Running the Tcl Script](#appendix-a-running-the-tcl-script)
- [Appendix B: Programming with FlashPro Express](#appendix-b-programming-with-flashpro-express)
- [Appendix C: Mi-V Firmware Configuration, HEX Generation, and Memory Initialization](#appendix-c-mi-v-firmware-configuration-hex-generation-and-memory-initialization)
  - [Mi-V Firmware Configuration](#mi-v-firmware-configuration)
  - [HEX File](#hex-file)
- [Appendix D: Troubleshooting Guide](#appendix-d-troubleshooting-guide)
  - [Link Training Issues](#link-training-issues)
  - [Video and Pixel-Clock Issues](#video-and-pixel-clock-issues)
  - [UART Diagnostic Messages](#uart-diagnostic-messages)
  - [Serial and UART Issues](#serial-and-uart-issues)
- [Documentation and Support](#documentation-and-support)
- [Glossary](#glossary)

<a name="features"></a>
## Features

The supported features of the DisplayPort-to-DP+HDMI passthrough design are as follows:

- **DisplayPort-to-DisplayPort path**
  - Single-Stream Transport (SST) on up to four lanes, with automatic link-rate negotiation across RBR, HBR, and HBR2.
  - Downstream DisplayPort link mirrors the upstream negotiated rate and retrains to the sink's capability.
- **DisplayPort-to-HDMI path**
  - Retransmits the recovered DisplayPort stream as HDMI TMDS output on three HDMI lanes.
  - Runs independently of the DP-to-DP path — the HDMI output does not depend on the DP-to-DP path being active.
- Both paths support **8 bits per color (8 bpc), RGB** video, **four pixels per clock**, and **2-channel 48 kHz LPCM audio**.
- Both paths support **dynamic resolution, refresh-rate, and link-rate switching** — the outputs retrack source changes automatically without a design reset (see [Table 1](#tested-configurations)).
- Supports **DisplayPort Alt Mode sources over USB Type-C** through a Type-C-to-DisplayPort cable or adapter.
- **Fabric-resident pixel path** — the pixel stream stays in FPGA fabric from receiver to both transmitters, with no external frame buffer and no software frame copies, so both outputs deliver low-latency, glitch-free video.

<a name="tested-configurations"></a>
## Tested Configurations

The design has been verified across the source formats below.

- **DisplayPort path (DP RX → DP TX)** — **RGB, 8 bpc, over HBR2 (5.4 Gbps) on four lanes** on both the upstream and downstream DisplayPort links.
- **HDMI path (DP RX → HDMI TX)** — the same recovered **RGB, 8 bpc** stream retransmitted on three HDMI TMDS lanes, with the serializer rate selected to match the active pixel clock.

Both outputs forward **48 kHz LPCM audio**, and the firmware follows live changes between these modes automatically on both paths.

<p align="center"><b>Table 1. Tested Configurations</b></p>

<div align="center">

| Resolution | Refresh Rate | Pixel Clock | H × V Total | Tested paths |
|---|---:|---:|---:|:---:|
| 3840 × 2160 | 60 / 59.94 Hz | 594.00 MHz | 4400 × 2250 | DP + HDMI |
| 3840 × 2160 | 50 Hz | 594.00 MHz | 5280 × 2250 | DP + HDMI |
| 3840 × 2160 | 30 / 29.97 Hz | 297.00 MHz | 4400 × 2250 | DP + HDMI |
| 3840 × 2160 | 25 Hz | 297.00 MHz | 5280 × 2250 | DP + HDMI |
| 3840 × 2160 | 24 / 23.976 Hz | 297.00 MHz | 5500 × 2250 | DP + HDMI |
| 2560 × 1080 | 120 Hz | 495.00 MHz | 3300 × 1250 | DP + HDMI |
| 2560 × 1080 | 100 Hz | 371.25 MHz | 2970 × 1250 | DP + HDMI |
| 2560 × 1080 | 60 Hz | 198.00 MHz | 3000 × 1100 | DP + HDMI |
| 2560 × 1080 | 50 Hz | 185.625 MHz | 3300 × 1125 | DP + HDMI |
| 2560 × 1080 | 30 / 29.97 Hz | 118.80 MHz | 3520 × 1125 | DP + HDMI |
| 2560 × 1080 | 25 Hz | 90.00 MHz | 3200 × 1125 | DP + HDMI |
| 1920 × 1080 | 120 Hz | 297.00 MHz | 2200 × 1125 | DP + HDMI |
| 1920 × 1080 | 100 Hz | 297.00 MHz | 2640 × 1125 | DP + HDMI |
| 1920 × 1080 | 60 / 59.94 Hz | 148.50 MHz | 2200 × 1125 | DP + HDMI |
| 1920 × 1080 | 50 Hz | 148.50 MHz | 2640 × 1125 | DP + HDMI |
| 1920 × 1080 | 30 / 29.97 Hz | 74.25 MHz | 2200 × 1125 | DP + HDMI |
| 1920 × 1080 | 25 Hz | 74.25 MHz | 2640 × 1125 | DP + HDMI |
| 1680 × 720 | 120 Hz | 198.00 MHz | 2000 × 825 | DP + HDMI |
| 1680 × 720 | 100 Hz | 165.00 MHz | 2000 × 825 | DP + HDMI |
| 1680 × 720 | 60 / 59.94 Hz | 99.00 MHz | 2200 × 750 | DP + HDMI |
| 1680 × 720 | 50 Hz | 82.50 MHz | 2200 × 750 | DP + HDMI |
| 1680 × 720 | 30 / 29.97 Hz | 59.40 MHz | 2640 × 750 | DP + HDMI |
| 1680 × 720 | 25 Hz | 59.40 MHz | 3168 × 750 | DP + HDMI |
| 1280 × 720 | 120 Hz | 148.50 MHz | 1650 × 750 | DP + HDMI |
| 1280 × 720 | 100 Hz | 148.50 MHz | 1980 × 750 | DP + HDMI |
| 1280 × 720 | 60 / 59.94 Hz | 74.25 MHz | 1650 × 750 | DP + HDMI |
| 1280 × 720 | 50 Hz | 74.25 MHz | 1980 × 750 | DP + HDMI |
| 1280 × 720 | 30 / 29.97 Hz | 74.25 MHz | 3300 × 750 | DP + HDMI |
| 1280 × 720 | 25 Hz | 74.25 MHz | 3960 × 750 | DP + HDMI |
| 1920 × 1080 | 144 Hz | 346.25 MHz | 2080 × 1157 | DP only |
| 1536 × 960 | 85 Hz | 144.00 MHz | 1696 × 1000 | DP only |
| 1440 × 900 | 60 Hz | 88.75 MHz | 1600 × 926 | DP only |
| 1440 × 576 | 50 Hz | 47.00 MHz | 1600 × 590 | DP only |
| 1360 × 768 | 60 Hz | 72.00 MHz | 1520 × 790 | DP only |
| 1280 × 1024 | 60 Hz | 90.75 MHz | 1440 × 1054 | DP only |
| 1280 × 960 | 60 Hz | 85.25 MHz | 1440 × 988 | DP only |
| 1280 × 768 | 60 Hz | 68.00 MHz | 1440 × 790 | DP only |

</div>

> ***Note:***
> - 4K60 RGB 8 bpc requires HBR2 / four lanes for bandwidth on the DP input; lower rate or lane counts cannot carry it (the driver re-trains and warns).
> - For a detailed list of supported features of the DPRX, DPTX, and HDMI TX IPs, see the respective IP user guides: [DPRX IP](https://www.microchip.com/en-us/products/fpgas-and-plds/ip-core-tools/displayport-rx), [DPTX IP](https://www.microchip.com/en-us/products/fpgas-and-plds/ip-core-tools/displayport-tx), and [HDMI TX IP](https://www.microchip.com/en-us/products/fpgas-and-plds/ip-core-tools/hdmi-tx).

<a name="tested-devices"></a>
## Tested Devices

<a name="tested-source-devices"></a>
### Tested Source Devices

This design has been interoperability-tested against the source devices and analyzer below, across the lane counts and resolutions listed for each device.

<p align="center"><b>Table 2. Tested Source Devices</b></p>

<div align="center">

| Source Device | Lanes Tested | Resolutions Tested | Color Depth | Color Mode | Audio |
| :--- | :---: | :---: | :---: | :---: | :---: |
| Unigraf `UCD-500` DP Analyzer | 4, 2, 1 | Up to 4K60 | 8 bpc | RGB | Yes |
| Dell® Latitude™ 5430 | 4, 2, 1 | Up to 4K60 | 8 bpc | RGB | Yes |
| Google® Pixel 8a | 4, 2 | 1080p60 | 8 bpc | RGB | Yes |
| Apple® iPad Air (4th generation or later) | 4 | 1080p60, 4K60 | 8 bpc | RGB | Yes |
| Apple® iPhone 15 or later | 4 | 1080p60 | 8 bpc | RGB | Yes |
| Dell OptiPlex™ 9020 | 4, 2, 1 | Up to 4K60 | 8 bpc | RGB | Yes |
| HP® Elite Tower vPro | 4, 2, 1 | Up to 4K60 | 8 bpc | RGB | Yes |
| NVIDIA® Jetson Orin | 4, 2, 1 | Up to 4K60 | 8 bpc | RGB | Yes |

</div>

> ***Note:*** Mobile source devices are supported through a USB Type-C port with DisplayPort Alt Mode video output.

<a name="tested-sink-devices"></a>
### Tested Sink Devices

The design has been interoperability-tested against the sink devices and analyzers below. DP and HDMI outputs are reported separately — sinks that were exercised on both outputs appear in both tables.

<p align="center"><b>Table 3. Tested DP Sink Devices</b></p>

<div align="center">

| Sink Device | DP Lanes / Link | Resolutions Tested | Color Depth | Color Mode | Audio / Channels |
| :--- | :---: | :---: | :---: | :---: | :---: |
| Unigraf `UCD-500` DP Analyzer | 4, 2, 1 | Up to 4K60 | 8 bpc | RGB | Yes / 2 |
| MSI MAG 274UPF | 4, 2, 1 | 1080p60, 4K60 | 8 bpc | RGB | Yes / 2 |
| BenQ Monitor | 4, 2, 1 | Up to 4K60 | 8 bpc | RGB | Yes / 2 |
| LG 24MP400-B | 4, 2, 1 | Up to 4K60 | 8 bpc | RGB | Yes / 2 |
| Samsung LC24RG50FQWXXL | 4, 2, 1 | Up to 4K60 | 8 bpc | RGB | Yes / 2 |
| ASUS VG28UQL1A | 4, 2, 1 | Up to 4K60 | 8 bpc | RGB | Yes / 2 |
| Philips 245C7QJSB | 4, 2, 1 | Up to 4K60 | 8 bpc | RGB | Yes / 2 |
| LG 27UL500-W | 4, 2, 1 | Up to 4K60 | 8 bpc | RGB | Yes / 2 |
| LG UltraGear 27GR93U | 4, 2, 1 | Up to 4K60 | 8 bpc | RGB | Yes / 2 |
| Dell 27 4K USB-C Hub Monitor | 4, 2, 1 | Up to 4K60 | 8 bpc | RGB | Yes / 2 |
| Acer KG281K | 4, 2, 1 | Up to 4K60 | 8 bpc | RGB | Yes / 2 |

</div>

<p align="center"><b>Table 4. Tested HDMI Sink Devices</b></p>

<div align="center">

| Sink Device | Resolutions Tested | Color Depth | Color Mode | Audio / Channels |
| :--- | :---: | :---: | :---: | :---: |
| MSI MAG 274UPF | 1080p60, 4K60 | 8 bpc | RGB | Yes / 2 |
| BenQ Monitor | Up to 4K60 | 8 bpc | RGB | Yes / 2 |
| LG 27UL500-W | Up to 4K60 | 8 bpc | RGB | Yes / 2 |
| LG UltraGear 27GR93U | Up to 4K60 | 8 bpc | RGB | No |
| Dell 27 4K USB-C Hub Monitor | Up to 4K60 | 8 bpc | RGB | Yes / 2 |
| Acer KG281K | Up to 4K60 | 8 bpc | RGB | Yes / 2 |
| Astro HDMI Analyzer | Up to 4K60 | 8 bpc | RGB | Yes / 2 |
| Teledyne LeCroy Quantum Data `M41h` HDMI Analyzer | Up to 4K60 | 8 bpc | RGB | Yes / 2 |

</div>

> ***Note:*** The commercial display sinks listed in [Table 3](#tested-sink-devices) and [Table 4](#tested-sink-devices) do not accept frame rates above 60 Hz on their advertised resolutions — their EDIDs cap at 60 Hz, and higher refresh-rate modes from [Table 1](#tested-configurations) (100 Hz, 120 Hz, 144 Hz, and the ultrawide 100/120 Hz rows) are **not** supported on these monitors. The higher-frame-rate rows in [Table 1](#tested-configurations) were verified only against the DisplayPort and HDMI protocol analyzers (Unigraf `UCD-500`, Astro HDMI Analyzer, Teledyne LeCroy Quantum Data `M41h`), which accept the full tested range.

<a name="demo-requirements"></a>
## Demo Requirements

The following table lists the hardware and software components required to run the demo.

<div>
  <p align="center"><b>Table 5.</b> Demo Requirements</p>
<div align="center">

| Category | Requirement | Description |
| :---: | :---: | :--- |
| **Hardware** | **PolarFire® Video Kit** | [MPF300-VIDEO-KIT-NS](https://www.microchip.com/en-us/development-tool/MPF300-VIDEO-KIT-NS)<br>Kit contents:<br>• PolarFire Video and Imaging board with MPF300T-1FCG1152E device<br>• Dual Camera Sensor board – VIDEO-DC-DUALCAM (not required for this demo design)<br>• 12V power pack/AC adapter<br>• USB 2.0 A male to mini-B |
| **Hardware** | **DisplayPort FMC Daughter Card** | [VIDEO-DC-DP](https://www.microchip.com/en-us/development-tool/VIDEO-DC-DP) with the PolarFire Video Kit FMC connector (J14); provides the DisplayPort Rx and DisplayPort Tx connectors used by this design |
| **Hardware** | **DisplayPort Cables** | Connect the DisplayPort source to the Rx connector and the DisplayPort sink to the Tx connector on the DisplayPort FMC daughter card |
| **Hardware** | **HDMI Cable** | Connects the HDMI output (J1) on the PolarFire Video Kit to the HDMI sink |
| **Hardware** | **DisplayPort Source** | Unencrypted PC, laptop, graphics card, or DisplayPort video generator; HDCP is not enabled in this design |
| **Hardware** | **DisplayPort Sink** | DisplayPort display or analyzer for observing the retransmitted DisplayPort stream |
| **Hardware** | **HDMI Sink** | HDMI display or analyzer for observing the retransmitted HDMI stream up to 4K 60 fps |
| **Hardware** | **PC or Laptop (optional)** | For UART monitoring and optional programming/debugging |
| **Software** | **FlashPro Express** | [FlashPro Express](https://www.microchip.com/en-us/products/fpgas-and-plds/fpga-and-soc-design-tools/programming-and-debug/lab) used to program the supplied job file |
| **Software** | **Libero® SoC Design Suite** | [Libero SoC](https://www.microchip.com/en-us/products/fpgas-and-plds/fpga-and-soc-design-tools/fpga/libero-software-later-versions) used to open, modify, and rebuild the design |
| **Software** | **Serial Terminal Software (optional)** | Tera Term/PuTTY or similar, for Mi-V UART monitoring |
| **Software** | **Device Drivers (optional)** | Required for USB-to-UART interface |
| **Documentation** | **PolarFire Video Kit Quick Start Guide** | Quick setup instructions |
| **Documentation** | **[DisplayPort Daughter Card User Guide](https://www.microchip.com/en-us/development-tool/VIDEO-DC-DP)** | DisplayPort FMC Daughter Card Schematics and Quick Start Guide |

</div>
</div>

> **Important:** The Libero SoC version and complete IP-core version list validated for each release are documented in the release notes on the [GitHub Releases](https://github.com/microchip-fpga-solutions/mpf300-video-kit-dprx-dptx/releases) page.

<a name="demo-prerequisites"></a>
## Demo Prerequisites

Before you begin:

1. Confirm that FlashPro Express is installed on the host PC and that the FlashPro programmer is detected by the operating system.
2. Download the packaged archive `mpf300-video-kit-dprx-dptx-hdmi_vxxxx.x_Job_Hex.zip` for this release from the [GitHub Releases](https://github.com/microchip-fpga-solutions/mpf300-video-kit-dprx-dptx/releases) page. Extract it to obtain the programming `.job` file (`dprx_dptx_hdmi_passthrough.job`) used with FlashPro Express and the firmware `.hex` file (`dprx_dptx_hdmi_passthrough.hex`). See [Appendix B: Programming with FlashPro Express](#appendix-b-programming-with-flashpro-express).
3. Obtain the DisplayPort FMC daughter card (VIDEO-DC-DP) and install it on the Video and Imaging Kit's FMC connector (J14) before applying power — see [Setting Up the Hardware](#setting-up-the-hardware).
4. Prepare a DisplayPort source, a DisplayPort display or analyzer for the DP TX output, and an HDMI display or analyzer for the HDMI TX output.
5. Use known-good cables for the DisplayPort input, DisplayPort output, and HDMI output connections.
6. If UART diagnostics are required, configure a serial terminal for 115200 baud, 8 data bits, no parity, 1 stop bit, and no flow control.

<a name="demo-setup"></a>
## Demo Setup

To set up the demo, follow these steps:

1. Set up the hardware.
2. (Optional) Set up the serial terminal.
3. Program the device — see [Appendix B: Programming with FlashPro Express](#appendix-b-programming-with-flashpro-express).

<a name="setting-up-the-hardware"></a>
### Setting Up the Hardware

Setting up the hardware involves installing the DisplayPort FMC daughter card (VIDEO-DC-DP) on the Video and Imaging Kit's FMC connector, and verifying the kit's jumper settings. The daughter card carries the DisplayPort Rx and DisplayPort Tx physical connectors; the Video and Imaging Kit's own on-board **HDMI TX** connector carries the HDMI output. The kit's on-board HDMI RX connector is not used by this design.

The following figure shows the DisplayPort FMC daughter card.

<div align="center">

<img src="Images/DP-FMC-Card-Connector-Side.png" width="70%">

</div>

<p align="center"><b>Figure 1. DisplayPort FMC Daughter Card — DisplayPort Rx and DisplayPort Tx</b></p>

The following figure shows the daughter card installed on the Video and Imaging Kit, with the relevant jumpers, switches, and the on-board HDMI TX connector identified.

<div align="center">

<img src="Images/Video-Kit-With-DP-FMC-Card-Setup.png" width="70%">

</div>

<p align="center"><b>Figure 2. PolarFire Video and Imaging Kit with DisplayPort FMC Daughter Card Installed and On-Board HDMI TX Active</b></p>

The following table lists the jumper and switch settings of the PolarFire Video and Imaging Kit used with this design.

<p align="center"><b>Table 6. Jumper and Switch Settings of the PolarFire Video and Imaging Kit</b></p>

<div align="center">

| Jumper / Switch | Position | Description |
| :---: | :---: | :--- |
| `J1` | HDMI TX connector | On-board HDMI TX output — the HDMI display or HDMI analyzer connects here. |
| `J14` | DisplayPort FMC | FMC connector — the DisplayPort daughter card (DisplayPort Rx and DisplayPort Tx) connects here. |
| `J15` | Open (default) | SPI Target/Initiator mode selection. Default selects SPI Initiator. |
| `J17` | Open | 100 kΩ pull-down for TRSTn. |
| `J19` | Pin 1–2 (default) | Default: `XCVR_VREF` is connected to ground. |
| `J24` / `J6` | Pin 1–3 (default) | Default: VDDAUX4 voltage is set to 2.5 V. Video Kit Rev 1 uses `J24`; Video Kit Rev 2 uses `J6`. |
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
4. Connect an HDMI display or analyzer to the on-board **HDMI Tx** connector (`J1`) on the Video and Imaging Kit.
5. Connect the host PC to the board using a USB mini cable at `J12`, for FlashPro Express programming and the optional Mi-V diagnostic UART.
6. Connect the 12 V power supply cable to `J20`.
7. Verify that the jumper and switch settings on the board are configured according to [Table 6](#setting-up-the-hardware).
8. Power up the board using the `SW4` slide switch.

> ***Note:*** The Video and Imaging Kit's on-board HDMI **RX** connector is not used by this design. Only the DisplayPort Rx and DisplayPort Tx connectors on the FMC daughter card and the on-board HDMI TX connector are active. Verify physical connector locations and jumper positions against the kit silkscreen and board documentation before applying power.

<a name="software-setup"></a>
### (Optional) Setting up the Serial Terminal

Video passthrough works without this step; connect the UART only if you want to observe receiver initialization, link training, HDMI TX bring-up, and timing-change diagnostics.

To set up the serial terminal, perform the following steps:

1. Connect the USB mini cable at `J12` on the PolarFire Video Kit to the host PC.
2. Switch **ON** the board's power supply using the `SW4` switch. The host PC should detect the on-board USB-UART chip — confirm this in the host PC's Device Manager.
3. Choose the **COM Port** labeled **FP5 Serial Converter C** in Device Manager.
4. Open PuTTY, TeraTerm, MobaXterm, or an equivalent application and configure the serial connection as follows:

   - **Baud rate:** 115200
   - **Data bits:** 8
   - **Stop bits:** 1
   - **Parity:** None
   - **Flow control:** None

<a name="running-the-demo"></a>
## Running the Demo

The passthrough reference design drives two downstream outputs — a DisplayPort transmitter and an HDMI transmitter — from the same upstream DisplayPort receiver. Either path can be exercised on its own, or both can be exercised together. Board programming and cable connections are covered in [Demo Setup](#demo-setup); the steps below assume the board has already been programmed with the supplied job file and the DisplayPort source, DisplayPort display, and HDMI display are already connected.

### DP-to-DP Path

To run the demo for the DisplayPort-to-DisplayPort path, perform the following steps:

1. Configure the DisplayPort source to generate the desired resolution and refresh rate.
2. Verify the output on the DisplayPort monitor or analyzer:
   - Power on the DisplayPort display or analyzer connected to the DP TX connector.
   - Confirm that the video resolution and audio output on the DisplayPort display match the video and audio generated by the source.

Changing the source resolution, refresh rate, or link rate retracks the downstream DisplayPort link automatically — no board reset or firmware reload is required.

### DP-to-HDMI Path

To run the demo for the DisplayPort-to-HDMI path, perform the following steps:

1. Configure the DisplayPort source to generate the desired resolution and refresh rate.
2. Verify the output on the HDMI monitor or analyzer:
   - Power on the HDMI display or analyzer connected to the on-board HDMI TX connector.
   - Confirm that the video resolution and audio output on the HDMI display match the video and audio generated by the source.

The HDMI output follows the upstream DisplayPort source directly and does not depend on a DisplayPort display being connected to the DP TX port. Changing the source resolution, refresh rate, or link rate retracks the HDMI output automatically.

<a name="design-resource-utilization"></a>
## Design Resource Utilization

The following tables list the resource utilization of the DisplayPort-to-DP + HDMI Passthrough design on the PolarFire® FPGA MPF300T-1FCG1152 device. These values might vary slightly for different Libero® runs, settings and seed values.

<br>

<div>
  <p align="center"><b>Overall Resource Utilization</b></p>
<div align="center">

| Resource | Used | Available | Utilization |
| :--- | :---: | :---: | :---: |
| 4LUT | 93,751 | 299,544 | 31.30% |
| DFF | 59,154 | 299,544 | 19.75% |
| User I/O (single-ended) | 20 | 512 | 3.91% |
| µSRAM (64×12) | 321 | 2,772 | 11.58% |
| LSRAM (20K) | 143 | 952 | 15.02% |
| Math (18×18) | 0 | 924 | 0.00% |
| H-Chip Global | 21 | 48 | 43.75% |
| Local Global | 12 | 1,008 | 1.19% |
| PLL | 5 | 8 | 62.50% |
| DRI | 1 | 1 | 100.00% |
| Transceiver Lanes | 8 | 16 | 50.00% |
| TX PLL | 2 | 11 | 18.18% |

</div>
</div>

<br>

<div>
  <p align="center"><b>Table 7.</b> Per-Module Resource Utilization</p>
<div align="center">

  | Module Name                     | 4LUT (Fabric & Interface) | DFF (Fabric & Interface) | µSRAM (64x12) | LSRAM (20K) |
  | ------------------------------- | :-----------------------: | :----------------------: | :-----------: | :---------: |
  | DISPLAY_PORT_RX_TOP_0           |           39,569          |          22,021          |      44       |     48      |
  | DISPLAY_PORT_TX_TOP_0           |           25,459          |          16,639          |      32       |     12      |
  | HDMI_TX_C0_0                    |           11,856          |          11,134          |      191      |      1      |
  | PROC_SUBSYSTEM_0                |           15,424          |           8,020          |      54       |     70      |
  | PF_XCVR_ERM_C2_0 (DP)           |            531            |            278           |       0       |      0      |
  | PF_XCVR_ERM_C3_0 (HDMI)         |             0             |             0            |       0       |      0      |
  | apb3_cts_0                      |             87            |            143           |       0       |      0      |
  | COREFIFO_C0_0                   |            221            |            231           |       0       |      2      |
  | COREFIFO_C1_0                   |            595            |            606           |       0       |     10      |
  | clocks_resets_0                 |             7             |            82            |       0       |      0      |
  | PF_CCC_C1_0                     |             0             |             0            |       0       |      0      |
  | PF_CCC_C3_0                     |             0             |             0            |       0       |      0      |

</div>
</div>


<a name="design-overview"></a>
## Design Overview

The passthrough reference design implements an upstream DisplayPort receiver and two downstream transmitters — a DisplayPort transmitter and an HDMI transmitter — connected through FPGA fabric. The DisplayPort receiver terminates the source link and recovers video timing, audio, and control information. The Mi-V processor manages the DisplayPort control plane and the HDMI TX bring-up, while the video stream is transported through dedicated FPGA logic and fanned out to both downstream cores.

<div align="center">

<img src="Images/DP-HDMI-Passthrough-Demo-Design.png" width="80%">

</div>

<p align="center"><b>Figure 3. DisplayPort-to-DP+HDMI Passthrough Demo Design</b></p>

<a name="data-path"></a>
### Data Path

<a name="passthrough-pipeline-architecture"></a>

The following block diagram illustrates the high-level architecture of the demo design.

<div align="center">

<img src="Images/DP-HDMI-Passthrough-Pipeline-Architecture.png" width="80%">

</div>

<p align="center"><b>Figure 4.</b> DisplayPort + HDMI Passthrough Architecture</p>

The following list provides the data flow for **DisplayPort-to-DisplayPort passthrough**:

1. **Video Acquisition**: A DisplayPort source (laptop, PC, mobile device, or protocol analyzer) sends video, audio, and control through a DisplayPort cable to the DisplayPort Rx connector on the DisplayPort FMC Daughter Card.
2. **Data Extraction**: The PolarFire transceiver (DP XCVR) first receives the DisplayPort signal and converts it electrically and protocol-wise. Then, the DisplayPort RX IP extracts the RGB video, audio, and Main Stream Attributes (MSA) from the stream.
3. **Pixel-Clock Regeneration**: The pixel clock is regenerated dynamically from the source's recovered M/N values on a dedicated clock-conditioning circuit and drives the downstream DisplayPort transmit path.
4. **Transmission**: The recovered RGB stream and audio are processed by the DisplayPort TX IP. The formatted DisplayPort stream is then transmitted by the same transceiver (DP XCVR) and routed through the DisplayPort Tx connector on the Daughter Card.
5. **Display**: Finally, the DisplayPort signal is sent through a DisplayPort cable to a DisplayPort sink (monitor or analyzer).
6. **Control and Link Management**:
   - **Upstream AUX and DPCD Discovery**: The Mi-V processor services the DisplayPort receiver AUX channel, writes the receiver's DPCD capability registers (link rates, lane counts, feature support), and waits for the upstream source to complete link training against the receiver.
   - **Downstream Sink Discovery**: After the receiver reports valid timing, the Mi-V processor reads the downstream DisplayPort sink's DPCD over the transmitter AUX channel to determine its maximum link rate, lane count, and feature set.
   - **Downstream Link Training**: The Mi-V processor sets the DisplayPort TX target link rate to the upstream-locked rate (clamped to the sink's capability) and drives downstream link training through the DisplayPort TX IP.
   - **Source-Change Following**: On a live source change, the Mi-V processor re-reads the recovered Main Stream Attributes (MSA), reprograms the pixel-clock CCC through the Dynamic Reconfiguration Interface (DRI), and either reprograms the transmitter's MSA in place or retrains the downstream link if the new source outgrows the trained bandwidth.

The following list provides the data flow for **DisplayPort-to-HDMI protocol conversion**:

1. **Video Acquisition**: A DisplayPort source (laptop, PC, mobile device, or protocol analyzer) sends video, audio, and control through a DisplayPort cable to the DisplayPort Rx connector on the DisplayPort FMC Daughter Card.
2. **Data Extraction**: The PolarFire transceiver (DP XCVR) first receives the DisplayPort signal and converts it electrically and protocol-wise. Then, the DisplayPort RX IP extracts the RGB video, audio, and Main Stream Attributes (MSA) from the stream.
3. **Pixel-Clock Regeneration**: The pixel clock is regenerated dynamically from the source's recovered M/N values on a dedicated clock-conditioning circuit. The regenerated pixel clock drives the HDMI transmit path through a jitter-attenuated PLL that cleans the clock before it reaches the HDMI serializer.
4. **Protocol Conversion**: The video data is processed by the HDMI TX IP, which reformats RGB video and 2-channel LPCM audio into the HDMI protocol. The HDMI audio clock-regeneration (ACR) parameters that correspond to the current source timing are produced in fabric and driven into the HDMI transmitter so HDMI audio stays coherent as the source changes.
5. **Transmission**: The HDMI-formatted video and audio are driven out on the on-board HDMI Tx connector through a second PolarFire transceiver (HDMI XCVR).
6. **Display**: The HDMI signal is sent through an HDMI cable to an HDMI sink (monitor or analyzer).
7. **Control and Link Management**:
   - **HDMI Serializer Reconfiguration**: On each source change, the Mi-V processor reconfigures the HDMI transceiver and TX PLL through the Dynamic Reconfiguration Interface (DRI) so the HDMI TMDS serializer rate matches the active pixel clock.
   - **HDMI Transmitter Configuration**: The Mi-V processor writes the HDMI TX IP control registers over AXI4-Lite to update the Video Identification Code (VIC) and audio clock-regeneration (ACR) settings for the current source timing.
   - **Source-Change Following**: The HDMI timing parameters are dynamically followed from the source MSA and updated independent of the DisplayPort TX link, so the HDMI output tracks source resolution and refresh-rate changes regardless of the state of the DP TX port.

<a name="libero-design-implementation"></a>
### Libero Design Implementation

The DisplayPort-to-DP + HDMI passthrough design uses a single top-level Libero SmartDesign hierarchy. The following figure shows the Libero SoC implementation of the top-level SmartDesign, with the DP transceiver quad, the HDMI transceiver and its TX PLL, the DP receiver and transmitter cores, the HDMI TX solution core, the dynamic pixel-clock CCC and DRI bridge, the clocks-and-resets block, and the Mi-V processor subsystem wired together.

<div align="center">

<img src="Images/Libero-SmartDesign-Top-Level.png" width="80%">

</div>

<p align="center"><b>Figure 5. Libero SoC Top-Level SmartDesign Implementation</b></p>

<a name="transceiver-and-ip-configuration"></a>
### Transceiver and IP Configuration

This section provides the details on the configuration of Transceivers and IPs.

<a name="dp-xcvr-configuration"></a>
#### DP XCVR Configuration

Key configuration details for the DP XCVR:

- The transceiver is configured in Tx and Rx Independent Mode so the DisplayPort receiver and DisplayPort transmitter can share a single four-lane transceiver.
- Four Rx lanes are used by the DisplayPort receiver and four Tx lanes are used by the DisplayPort transmitter, with a per-lane PCS-Fabric interface width of 40 bits.
- The DisplayPort data rate on each lane supports RBR, HBR, and HBR2, with HBR2 (5.4 Gbps) as the maximum.
- Dedicated RX CDR reference clocking is used with Lock-to-Data mode on the receiver side.
- The Physical Medium Attachment (PMA) settings of the transmit side are managed dynamically through the DRI unit, so the DP transmitter can mirror the upstream source's negotiated link rate at runtime.

<div align="center">
<img src="Images/DP-XCVR-Configurator.png" width="55%" />
<p><b>Figure 6.</b> DP XCVR Configurator Window</p>
</div>

<a name="hdmi-xcvr-configuration"></a>
#### HDMI XCVR Configuration

Key configuration details for the HDMI XCVR:

- The transceiver is configured in Tx-only mode for HDMI TMDS output.
- Three Tx lanes are connected to the HDMI TX IP core (one each for the R, G, and B TMDS channels), with a per-lane PCS-Fabric interface width of 40 bits.
- The HDMI TX_PLL is run in Jitter-Cleaning Mode with the JA (jitter-attenuator) sub-block enabled, so the HDMI serializer sees a cleaned reference even when the fabric-side pixel clock is regenerated.
- The Physical Medium Attachment (PMA) settings are managed dynamically through the DRI unit, so a single bitstream covers the full supported resolution range by reconfiguring the HDMI serializer rate at runtime to follow source resolution changes.

<div align="center">
<img src="Images/HDMI-XCVR-Configurator.png" width="55%" />
<p><b>Figure 7.</b> HDMI XCVR Configurator Window</p>
</div>

<a name="dynamic-reconfiguration-interface"></a>
#### Dynamic Reconfiguration Interface Configurator

<div align="center">
<img src="Images/DRI_Configurator.png" width="55%" />
<p><b>Figure 8.</b> Dynamic Reconfiguration Interface (DRI) Configurator Window</p>
</div>

#### DP RX IP Configuration

The DP RX IP is configured for four DisplayPort lanes, 8 bits per component RGB, four pixels per clock, HDCP disabled, with the on-chip video retimer enabled and an AXI4-Stream audio interface.

<div align="center">
<img src="Images/DP-RX-Configurator.png" width="55%" />
<p><b>Figure 9.</b> DP RX IP Configurator Window</p>
</div>

#### DP TX IP Configuration

The DP TX IP is configured for four DisplayPort lanes, 8 bits per component RGB, four pixels per clock, with Audio SDP enabled for a stereo default channel count and input-timing measurement enabled so the transmitter can follow the DP RX MSA automatically.

<div align="center">
<img src="Images/DP-TX-Configurator.png" width="55%" />
<p><b>Figure 10.</b> DP TX IP Configurator Window</p>
</div>

#### HDMI TX IP Configuration

The HDMI TX IP is configured for 8 bits per component RGB, four pixels per clock, two-channel audio enabled, with an AXI4-Lite control interface for runtime VIC / AVI / VSIF / DRM configuration.

<div align="center">
<img src="Images/HDMI-TX-Configurator.png" width="55%" />
<p><b>Figure 11.</b> HDMI TX IP Configurator Window</p>
</div>

#### HDMI TX PLL Configuration

The HDMI TX PLL is run in Jitter-Cleaning Mode with its JA (Jitter-Attenuation) sub-block enabled, so the HDMI TMDS serializer sees a cleaned reference even when the fabric-side pixel clock is being regenerated. The DRI unit is enabled so the HDMI serializer can be reconfigured dynamically at runtime to follow source resolution changes.

<div align="center">
<img src="Images/HDMI-TX-PLL-Configurator.png" width="55%" />
<p><b>Figure 12.</b> HDMI TX PLL Configurator Window</p>
</div>

<a name="clock-architecture"></a>
### Clock Architecture

The following block diagram shows the clock architecture of the passthrough design.

<br>
<div align="center">

<img src="Images/Clock-Architecture.png" width="80%">

</div>

<p align="center"><b>Figure 13. Clock Architecture</b></p>

The following table shows the principal clock domains in the design.

<p align="center"><b>Table 8. Clock Domain Signals</b></p>

<div align="center">

| Clock Name | Clock Source | Clock Frequency | Purpose |
| :---: | :---: | :---: | :--- |
| CLK_IN | Board oscillator | 27 MHz | Reference for the PF_CCC_C0 clock generator |
| AUX_CLK_I | PF_CCC_C0 | 100 MHz | DisplayPort AUX-channel processing |
| PCLK_I | PF_CCC_C0 | 50 MHz | Mi-V processor and APB peripheral clock |
| XCVR_CNTL_CLK_I | PF_CCC_C0 | 40 MHz | PolarFire transceiver control clock |
| RX Recovered Clock | PF_XCVR_ERM_C2 | Link-rate dependent | DisplayPort receiver PCS and stream recovery |
| Dynamic Pixel Clock | PF_CCC_C3 | Source-mode dependent | Retimed video and output timing |
| HDMI TX_PLL Output | PF_TX_PLL_C0 (JA sub-block) | Source-mode dependent | Jitter-attenuated reference for the HDMI TX serializer |
| HDMI TMDS Clock | PF_XCVR_ERM_C3 | Source-mode dependent | HDMI TX serializer-side clock for the R, G, and B TMDS channels |
| HDMI AUD_CLK | PF_CCC_C1 | Tracks HDMI TMDS clock | HDMI TX audio clock |

</div>

> ***Note:*** PCLK_I is generated by requesting 50 MHz from PF_CCC_C0; PolarFire cannot hit that value exactly from its reference and the design selects the CCC's "Actual Higher" output, **51.652 MHz**. The Mi-V firmware uses the real 51.652 MHz value (not the nominal 50 MHz request) to derive UART baud and firmware delay timing. The HDMI TX register clock is also derived from this same clock.

<a name="reset-architecture"></a>
### Reset Architecture

The following block diagram shows the reset architecture of the passthrough design.

<br>
<div align="center">

<img src="Images/Reset-Architecture.png" width="80%">

</div>

<p align="center"><b>Figure 14. Reset Architecture</b></p>

The reset integration uses PLL-lock and device-initialization status as inputs to the CoreReset instances. PF_INIT_MONITOR emits XCVR_INIT_DONE, which is routed to the DisplayPort transceiver reset pins. The figure shows the relevant reset nets at the top-level integration; it does not claim a universal release-order guarantee for every vendor-IP subdomain.

<p align="center"><b>Table 9. Reset Signals</b></p>

<div align="center">

| Reset Source or Domain | Operation |
| :---: | :--- |
| PF_INIT_MONITOR | Controls device initialization sequencing and releases logic after FPGA initialization is complete. |
| PLL and CCC Lock Signals | Feed the reset-generation logic. The pixel-clock PLL lock and the CCC lock signals are used by the corresponding CoreReset instances. |
| DEVICE_INIT_DONE | Is ANDed with the relevant CCC lock before generation of the main fabric reset. |
| XCVR_INIT_DONE | Is emitted by PF_INIT_MONITOR and drives the DisplayPort transceiver reset pins. |
| DisplayPort RX Reset | Uses the main fabric reset and a dedicated pixel-clock-domain reset gated on the recovered pixel-clock CCC lock. |
| DisplayPort TX Reset | Uses a dedicated video-domain reset for the TX link and the main fabric reset for auxiliary/control-side resets. |
| HDMI TX Reset | Uses the main fabric reset for the control-side reset and a dedicated HDMI-TX-domain reset for the serializer. |
| Mi-V / APB Reset | Uses the main fabric reset for the processor-subsystem reset connection. |

</div>

<a name="software-implementation"></a>
### Software Implementation

The Mi-V firmware implements the DisplayPort RX-to-(DP TX + HDMI TX) control path on the Mi-V processor subsystem, using local processor interrupts for upstream AUX, DPCD, HPD, and transmitter event lines.

The firmware brings up the receiver first, then the two transmitters:

- Initialize the receiver capabilities and service AUX requests.
- Regenerate the recovered pixel clock on the dynamic CCC.
- Discover the downstream DisplayPort sink and train the DisplayPort transmitter.
- Bring up the HDMI transmitter and follow source link and timing changes on both outputs.

Video pixels stay in FPGA fabric and do not pass through the processor — the Mi-V handles only the control plane.

The firmware uses the memory-mapped peripherals described below.

<a name="design-memory-map"></a>
#### Design Memory Map

The following figure shows the principal memory-mapped regions used by the Mi-V firmware.

<div align="center">

<img src="Images/Memory-Map.png" width="80%">

</div>

<p align="center"><b>Figure 15. Key Mi-V Address Map</b></p>

<p align="center"><b>Table 10. Memory-Mapped Peripherals</b></p>

<div align="center">

| Address | Peripheral | Function |
| :---: | :---: | :--- |
| `0x8000_0000` | On-chip SRAM (64 KiB) | Mi-V firmware image and data |
| `0x8100_0000` | User Crypto | PolarFire user-crypto base |
| `0x7000_0000` | UART | UART diagnostics (115200 8N1) |
| `0x7000_1000` | DisplayPort TX IP | DP TX configuration, AUX, training, video, and audio registers |
| `0x7000_2000` | PolarFire System Services | Device system-services interface |
| `0x7000_3000` | DisplayPort RX IP | DP RX configuration, AUX, DPCD, MSA, audio, and status registers |
| `0x7000_5000` | GPIO | Board status / interrupts |
| `0x7000_9000` | APB3 CTS Mapper | HDMI ACR CTS / VIC selector |
| `0xA000_0000` | DRI window (PF_DRI_C0) | Dynamic pixel-clock CCC and HDMI transceiver reconfiguration |
| `0xB000_0000` | HDMI TX AXI4-Lite | HDMI TX register block (VIC, AVI-InfoFrame, VSIF, DRM, GCP, scrambler, reset) |

</div>

<a name="mi-v-firmware-architecture"></a>
#### Mi-V Firmware Architecture

The following diagram illustrates the firmware runtime flow.

<div align="center">

<img src="Images/Mi-V-Firmware-Architecture.png" width="80%">

</div>

<p align="center"><b>Figure 16. Mi-V Firmware Architecture</b></p>

The firmware runtime flow follows the stages shown in Figure 16:

- **Boot platform** — initialize GPIO, timers, interrupts, and UART diagnostics.
- **Initialize the DisplayPort receiver** — configure DPCD, enable AUX and HPD, make the receiver visible to the upstream source.
- **Wait for valid source timing** — read receiver MSA geometry and wait for a stable report before continuing.
- **Set the pixel clock** — read the M and N values recovered from the DisplayPort stream, regenerate the pixel clock on the dynamic CCC, and apply the HDMI serializer DRI from the same source timing.
- **Fork into two independent output pipelines, brought up in parallel:**
  - **DP-to-DP TX pipeline** — discover the downstream DisplayPort sink, run downstream link training, and follow the receiver MSA.
  - **DP-to-HDMI TX pipeline** — configure the HDMI transmitter over AXI4-Lite (scrambler, SCDC, EDID), drive the APB3 CTS mapper, and follow the receiver MSA. This pipeline runs from the recovered receiver video and is not gated on DisplayPort TX link training.
- **Steady-state service loop** — service receiver and transmitter interrupts, hot-plug events, source audio detection, and UART diagnostics. Three source-change paths are handled:
  - **RX-side pixel-clock tracking** — reprograms the CCC and the HDMI serializer DRI on every receiver timing change.
  - **Receiver MSA / timing change** — reprograms the DisplayPort TX MSA and rewrites the HDMI VIC and ACR selector in place.
  - **Receiver link-rate change or insufficient downstream bandwidth** — restarts the DisplayPort TX initialization and training; the HDMI output is unaffected and continues on the regenerated pixel clock.

<a name="appendix-a-running-the-tcl-script"></a>
## Appendix A: Running the Tcl Script

Tcl scripts are provided in the [`hw/`](hw/) folder to regenerate the Libero project for the passthrough reference design.

To run the Tcl flow, perform the following steps:

1. Launch **Libero® SoC** software.
2. Click **Project** &gt; **Execute Script**.
3. Browse to the [`hw/`](hw/) folder in this repository and select `script.tcl`.
4. Click **Run**.

After successful execution, the Libero project is created inside the [`hw/`](hw/) directory.

The full Tcl folder structure and a per-file description are documented in [`hw/README.md`](hw/README.md). IP-core versions are declared in one place, [`hw/common/common.tcl`](hw/common/common.tcl); the validated Libero SoC version and the complete core version list for each release are in that release's notes on the [GitHub Releases](https://github.com/microchip-fpga-solutions/mpf300-video-kit-dprx-dptx/releases) page. For Tcl command syntax, see the [*Libero SoC Tcl Command Reference Guide*](https://coredocs.s3.amazonaws.com/Libero/2025_1/Tool/libero_soc_tcl_cmd_ref_ug.pdf). For questions about running the Tcl script, contact [Microchip Technical Support](https://www.microchip.com/support).

<a name="appendix-b-programming-with-flashpro-express"></a>
## Appendix B: Programming with FlashPro Express

This appendix describes how to program the PolarFire device with the `dprx_dptx_hdmi_passthrough.job` file using FlashPro Express.

To program the device, perform the following steps:

1. Extract the programming `.job` file (`dprx_dptx_hdmi_passthrough.job`) from the packaged archive `mpf300-video-kit-dprx-dptx-hdmi_vxxxx.x_Job_Hex.zip` downloaded from the [GitHub Releases](https://github.com/microchip-fpga-solutions/mpf300-video-kit-dprx-dptx/releases) page. The same archive also contains the firmware `.hex` file (`dprx_dptx_hdmi_passthrough.hex`) already baked into this `.job` file — it does not need to be programmed separately.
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
10. Close **FlashPro Express**, or in the **Project** tab click **Exit**. The PolarFire device is now programmed — connect the DisplayPort source and the HDMI display before continuing.

For detailed programming information, see the [FlashPro Express User Guide](https://ww1.microchip.com/downloads/aemDocuments/documents/FPGA/swdocs/libero/flashpro_express_ug_2025_1.pdf).

<a name="appendix-c-mi-v-firmware-configuration-hex-generation-and-memory-initialization"></a>
## Appendix C: Mi-V Firmware Configuration, HEX Generation, and Memory Initialization

<a name="mi-v-firmware-configuration"></a>
### Mi-V Firmware Configuration

The design uses a Mi-V RV32 soft processor rather than a hard Microprocessor Subsystem. The processor firmware is stored in initialized on-chip SRAM and uses local processor interrupts for DisplayPort receiver and transmitter events. The software must preserve the hardware memory map, DRI interface, UART base address, and retimer-control interface expected by the FPGA design.

The firmware uses the Mi-V processor subsystem and a RISC-V Cross GCC build environment. The application is a DisplayPort control-plane driver for the RX-to-(DP TX + HDMI TX) fan-out.

<a name="hex-file"></a>
### HEX File

`dprx_dptx_hdmi_passthrough.hex` is the firmware initialization file included with the FPGA project. Libero incorporates the selected HEX file into FPGA programming data when the design is rebuilt.

If you are not rebuilding the design, the same `dprx_dptx_hdmi_passthrough.hex` is also packaged together with `dprx_dptx_hdmi_passthrough.job` in the `mpf300-video-kit-dprx-dptx-hdmi_vxxxx.x_Job_Hex.zip` archive on the [GitHub Releases](https://github.com/microchip-fpga-solutions/mpf300-video-kit-dprx-dptx/releases) page — the firmware is already programmed into the device as part of the `.job` file, so the HEX file is provided only for reference.

<a name="appendix-d-troubleshooting-guide"></a>
## Appendix D: Troubleshooting Guide

This appendix lists common issues seen while bringing up the passthrough demo, the UART message associated with each condition, and how to resolve them. Messages are quoted as they appear on the diagnostic UART console.

<a name="link-training-issues"></a>
### Link Training Issues

<p align="center"><b>Table 11. Link Training Issues</b></p>

<div align="center">

| Symptom | Likely Cause | Fix |
| :--- | :--- | :--- |
| UART never prints `[DP] RX ready -> starting TX (software HPD pulse)`; downstream link training never starts | The receiver has not yet observed two consecutive ready polls of valid received MSA, so the firmware never issues the software HPD pulse that starts downstream training (see [RX-First Bring-Up](#passthrough-pipeline-architecture)). | Confirm the DisplayPort source is connected to DP RX, powered, and actively outputting video rather than just link-trained with a blanked stream. Look for `[DP] RX sink initialized` in the UART log as the first checkpoint; if that never appears, check the upstream cable and source before looking at the downstream link. |
| No downstream video; UART shows `[DP] *** Link training FAILED — link is down ***` | Clock Recovery (CR) or Channel Equalization (EQ) was exhausted at every link rate/lane count the firmware tried (training fell back until no configuration remained). | Check the UART log for the sequence of `[DP] Falling back to:` messages leading up to the failure. If it fell back to RBR / 1 lane and still failed, verify the sink is a genuine DisplayPort input (not a passive DP++/adapter) and that the cable supports the required rate. Video is intentionally not started after a training failure, to avoid emitting corrupt frames. |
| UART repeats `[DP] CR phase exhausted, dropping link config` followed by `[DP] Falling back to: <rate>/<lanes>` | The sink could not achieve Clock Recovery at the attempted rate/lane combination. | This is the normal fallback path — training should complete at the next lower configuration. If it keeps falling back to RBR / 1 lane, check the cable quality, length, and connector seating. |
| UART shows `[DP] EQ phase exhausted (CR lost), dropping link config` | Clock Recovery was lost partway through Channel Equalization (marginal signal integrity). | Re-seat the cable and connectors. The design automatically retries at a lower link configuration. |
| UART repeats `[DP] CR mismatch, restart LT` then `[DP] CR retry max reached` | The sink reported inconsistent per-lane voltage-swing status during training. | Usually transient. If persistent, try a different sink or cable — training continues after the retry budget is exhausted rather than deadlocking. |
| Video drops shortly after training; UART shows `[MEAS] WARNING: link bandwidth insufficient for mode after retrain; best-effort video` | The source's resolution/frame-rate needs more bandwidth than the currently trained link rate/lane count provides. | The firmware retrains at a higher configuration automatically if the sink supports it. If the sink is rate/lane-limited, reduce the source resolution or frame rate to one in [Table 1](#tested-configurations). |

</div>

<a name="video-and-pixel-clock-issues"></a>
### Video and Pixel-Clock Issues

<p align="center"><b>Table 12. Video and Pixel-Clock Issues</b></p>

<div align="center">

| Symptom | Likely Cause | Fix |
| :--- | :--- | :--- |
| Garbage or randomly-colored pixels with stable geometry, following a source resolution/frame-rate change | The RX video retimer's read/write phase was disturbed by the pixel-clock re-lock during reconfiguration. Both DP and HDMI outputs share the same retimer. | The design recovers automatically — the RX retimer resets itself in hardware on a detected resolution change, and the next source mode change re-establishes correct phase within a few frames. A power cycle is not required; if the condition persists across a subsequent mode change, check the source/cable. |
| UART repeats `[PIXCLK] gate rejected (period glitch); \|err_ticks\| = ` | The genlock period servo saw a sample outside its sanity range (a dropped/extra frame or a transient glitch) and skipped correcting on it, rather than moving the clock on bad data. | Normal protective behavior — the message is rate-limited and the servo continues on the next valid sample. Persistent repetition alongside visible scroll/drift suggests investigating the source's frame-timing stability. |
| UART shows `[PIXCLK] !! NO SOLUTION (M/N or f_ref out of range) -> keeping current clock` | The receiver's recovered M/N or reference frequency briefly falls outside the dynamic CCC's valid VCO/divider range. | Usually transient during a resolution change; the design keeps the previous pixel clock until a valid M/N is available. If persistent, confirm the source is generating one of the modes in [Table 1](#tested-configurations). |
| UART shows `[PIXCLK] !! APPLY FAILED` | The DRI write that programs the dynamic CCC did not complete. | Power-cycle and reprogram the board. If it recurs, confirm `PF_DRI_C0` and `PF_CCC_C3` are both present and correctly connected in the Libero design. |
| UART shows `[PIXCLK] PI: lost lock (\|err\|>DROP) -> re-arm coarse` or `video stalled (seq frozen) -> re-arm coarse` | A source rate/resolution change moved the pixel frequency beyond the fine-trim servo's range, or the source stopped producing active video. | Normal recovery path — the coarse M/N pre-lock re-acquires automatically. If video never returns, confirm the source is actively outputting video. |

</div>

<a name="uart-diagnostic-messages"></a>
### UART Diagnostic Messages

<p align="center"><b>Table 13. UART Diagnostic Messages</b></p>

<div align="center">

| Message | Meaning |
| :---: | :--- |
| `[DP] RX->TX loopback firmware starting (new proc)` | Firmware entry banner printed at power-up. |
| `[DP] build: loopback newproc-port r15 rx-rate-mirror+dri-offsets+hdmi (EI0=RX EI3=TX) <date> <time>` | Build label with compile-time date/time; identifies the firmware revision running on the board. |
| `[PIXCLK] genlock ENABLED - coarse pre-lock + glitchless FRACIN trim` | Reports the compiled pixel-clock regeneration mode at boot. The servo drives both the DP TX and the HDMI TX pixel domains, with the HDMI TX_PLL's jitter attenuator cleaning the fractional-N phase noise before it reaches the HDMI output. |
| `[DP] RX sink initialized` | DP receiver DPCD/capability registers are configured; the receiver is ready to accept AUX transactions and training from the upstream source. |
| `[PIXCLK] coarse applied OK (genlock trim now active)` | The coarse M/N pre-lock succeeded and the fine FRACIN trim servo has taken over. |
| `[DP] RX ready -> starting TX (software HPD pulse)` | Two consecutive ready polls of valid received MSA were observed; the firmware starts the downstream DP transmitter and the HDMI TX. |
| `[DP] Init complete` | Downstream AUX/HPD timing is configured and the interrupt-driven DP link-training state machine has been started. |
| `[DP] Sink TPS3 supported` / `[DP] Sink TPS3 not supported` | Capability the downstream DP sink advertised for Training Pattern 3 (Channel Equalization). |
| `[DP] Sink enhanced framing supported` / `[DP] Sink enhanced framing NOT supported` | Capability the downstream DP sink advertised for enhanced framing symbol sequences. |
| `[DP] Negotiated link: <rate> / <lanes>` | Result of downstream DP link negotiation — the RX-mirrored source rate, clamped to the sink's advertised capability. |
| `[DP] Link training complete` | Downstream DP link training succeeded. Video is started on success. |
| `[DP] Measurement disabled (g_MEAS_EN=0) - static timing` | Reported at boot when the compiled firmware image does not include input-timing auto-detection; video timing stays fixed at the compiled-in fallback. |
| `[MEAS] audio detected, fs (Hz) = <n>` | Detected incoming DP audio sample rate; reprinted whenever the sample rate changes. |
| `[RXFOLLOW] source mode change -> re-program TX MSA` | A resolution or frame-rate change was detected; DP video timing is reprogrammed in place and the HDMI TX VIC/CTS selector is rewritten. |
| `[RXFOLLOW] mode exceeds link BW - re-training from max` | A live source resolution/rate change needs more bandwidth than the currently trained downstream DP link provides; the firmware re-trains at its maximum configuration. |
| `[RXFOLLOW] WARNING: link BW insufficient after retrain; best-effort` | Even the maximum link configuration cannot carry the new source mode; video continues on a best-effort basis. Reduce the source resolution/frame-rate to one in [Table 1](#tested-configurations). |
| `[HDMI] source data rate not supported` | The current source pixel rate is outside the HDMI transmitter's supported operating range; HDMI output is suppressed for this mode. DP outputs are unaffected. |

</div>

<a name="serial-and-uart-issues"></a>
### Serial and UART Issues

<p align="center"><b>Table 14. Serial and UART Issues</b></p>

<div align="center">

| Symptom | Likely Cause | Fix |
| :--- | :--- | :--- |
| No COM port appears on the host PC | UART/USB adapter not connected, or its driver not installed | Reconnect the UART cable or adapter; install the vendor USB-to-UART driver if the host does not detect it. |
| COM port present but no output | Wrong port selected, or terminal not configured for 115200 8N1 | In PuTTY/TeraTerm/Minicom, select the correct port and set baud = 115200, data = 8 bits, parity = none, stop = 1 bit, flow control = none. |
| UART shows garbled characters | Baud-rate mismatch | Confirm the terminal is set to exactly 115200 baud. |
| No boot banner at startup | Firmware not programmed, or UART logging compiled out | Reprogram the board; confirm UART diagnostic logging is enabled in the built firmware image. |

</div>

<a name="documentation-and-support"></a>
## Documentation and Support

- **Microchip FPGA Support**: Contact the [Microchip Technical Support Center](https://www.microchip.com/support). Include the FPGA device part number, select the appropriate case category, and upload the relevant design files when creating a technical support case.
- **Customer Service** (non-technical product support): From North America, call **800.262.1060**. From the rest of the world, call **650.318.4460**. Fax, from anywhere in the world, **650.318.8044**.
- **Referenced documents**:
  - [UG0856: PolarFire FPGA Video Kit User Guide](https://ww1.microchip.com/downloads/aemDocuments/documents/FPGA/ProductDocuments/UserGuides/PolarFire_FPGA_Video_Kit_UG0856_V2.pdf)
  - [DisplayPort FMC Daughter Card User Guide](https://www.microchip.com/en-us/development-tool/VIDEO-DC-DP)
  - [DisplayPort RX IP](https://www.microchip.com/en-us/products/fpgas-and-plds/ip-core-tools/displayport-rx), [DisplayPort TX IP](https://www.microchip.com/en-us/products/fpgas-and-plds/ip-core-tools/displayport-tx), and [HDMI TX IP](https://www.microchip.com/en-us/products/fpgas-and-plds/ip-core-tools/hdmi-tx) user guides
  - [FlashPro Express User Guide](https://ww1.microchip.com/downloads/aemDocuments/documents/FPGA/swdocs/libero/flashpro_express_ug_2025_1.pdf)
  - [Libero SoC Tcl Command Reference Guide](https://coredocs.s3.amazonaws.com/Libero/2025_1/Tool/libero_soc_tcl_cmd_ref_ug.pdf)

<a name="glossary"></a>
## Glossary

The following table lists terms and definitions used in this document.

<p align="center"><b>Table 15. Terms and Definitions</b></p>

<div align="center">

| Term | Definition |
| :---: | :--- |
| **ACR** | Audio Clock Regeneration — HDMI mechanism for recovering the audio sample clock from CTS / N values transmitted with the video. |
| **APB** | Advanced Peripheral Bus |
| **AUX** | DisplayPort auxiliary channel used for link management, DPCD, and EDID traffic |
| **AVI** | HDMI Auxiliary Video Information InfoFrame |
| **CCC** | Clock Conditioning Circuit |
| **CEA / CTA** | Consumer Electronics Association / Consumer Technology Association — video-format standards (VICs, timings) |
| **CTS** | HDMI Cycle Time Stamp — divisor value paired with N for audio clock regeneration |
| **DPCD** | DisplayPort Configuration Data |
| **DRI** | Dynamic Reconfiguration Interface |
| **DRM (InfoFrame)** | Dynamic Range and Mastering InfoFrame (HDR metadata) |
| **EDID** | Extended Display Identification Data |
| **FPGA** | Field-Programmable Gate Array |
| **GCP** | HDMI General Control Packet |
| **HDCP** | High-bandwidth Digital Content Protection |
| **HPD** | Hot-Plug Detect |
| **LPCM** | Linear Pulse-Code-Modulated audio |
| **LSRAM** | Large SRAM block in the PolarFire fabric |
| **MSA** | DisplayPort Main Stream Attributes |
| **M/N** | DisplayPort clock ratio used to communicate pixel timing |
| **PCS** | Physical Coding Sublayer |
| **TMDS** | Transition-Minimized Differential Signaling — HDMI physical-layer encoding |
| **UART** | Universal Asynchronous Receiver/Transmitter |
| **VIC** | Video Identification Code — CEA/CTA-861 numeric identifier for a video mode |
| **VSIF** | HDMI Vendor-Specific InfoFrame |
| **XCVR** | High-speed serial transceiver |

</div>
