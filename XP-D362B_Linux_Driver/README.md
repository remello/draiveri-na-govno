# Xprinter XP-D362B Linux Driver (Raspberry Pi / ARM64 / x86)

## Overview

This package provides a driver solution for the Xprinter XP-D362B (and related models XP-D363B, XP-D364B, XP-D10, XP-D11) for Linux, specifically optimized for Raspberry Pi.

The original manufacturer file (`XP-D362B_D363BD364BD10D11驱动2025.09.01.exe`) is a Windows-only installer. Our analysis of this file confirms that it contains Windows PE32/PE32+ binaries (DLLs) for x86, amd64, and Windows-on-ARM, which **cannot** be executed on Linux.

However, decoding the Windows driver binaries revealed a critical configuration string:
`"Description": "Languages: 1 = ESC, 2 = TSPL, 4 = ZPL, 8 = XPL"`

This confirms that the XP-D362B hardware supports **ZPL (Zebra Programming Language)** and **TSPL** emulation modes. This allows us to use standard, high-quality open-source Linux drivers (Zebra ZPL) to drive this printer natively without requiring the proprietary Windows binaries.

## Supported Models
- XP-D362B
- XP-D363B
- XP-D364B
- XP-D365B
- XP-D366B
- XP-D10
- XP-D11
- XP-D19

## Installation

### Automated Installer

1.  Connect your printer via USB and turn it on.
2.  Open a terminal in this directory.
3.  Run the installation script:

```bash
chmod +x install.sh
sudo ./install.sh
```

The script will:
- Install the necessary CUPS printing system and Zebra drivers.
- Detect your connected Xprinter.
- Configure it using the `Zebra ZPL Label Printer` driver (which provides the best compatibility for labels).
- Set up the printer queue.

### Manual Installation (CUPS Web Interface)

If you prefer manual configuration:

1.  Ensure `cups` and `printer-driver-zebra` are installed:
    ```bash
    sudo apt update
    sudo apt install cups printer-driver-zebra
    ```
2.  Open a web browser and go to `http://localhost:631`.
3.  Go to **Administration** > **Add Printer**.
4.  Select your detected USB Printer (e.g., `Xprinter XP-D362B` or `Unknown`).
5.  Connection: Keep as is.
6.  Name: `Xprinter_XP-D362B`.
7.  **Make/Model Selection**:
    - Select **Zebra** as the manufacturer.
    - Select **Zebra ZPL Label Printer** as the model. (Do not select EPL unless ZPL fails).
8.  Set your default media size (e.g., 4x6 inch) in the printer options.

## Technical Details (Decoded from EXE)

For advanced users, here are the findings from the `XP-D362B...exe` analysis:
- **File Type**: 7-Zip Self-Extracting Archive containing a Windows Driver Package.
- **Architectures**: i386, amd64, arm (Windows 32-bit ARM), arm64 (Windows 64-bit ARM).
- **Binaries**: `xpv6drv6.dll` (GDI Driver), `xpv6mon.dll` (Language Monitor).
- **Emulation Support**: The driver strings verify support for `ESC` (ESC/POS), `TSPL` (TSC), `ZPL` (Zebra), and `XPL`.
- **Sensors**: Gap, BlackMark.
- **Print Mode**: Direct Thermal (DT), Thermal Transfer (TT).

This Linux driver setup utilizes the **ZPL** emulation capability.
