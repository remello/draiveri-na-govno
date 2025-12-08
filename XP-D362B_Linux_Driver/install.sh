#!/bin/bash
set -e

# Xprinter XP-D362B Linux Installer
# Based on decoded driver analysis confirming ZPL/TSPL emulation support.

echo "=================================================="
echo "   Xprinter XP-D362B Linux Setup (ZPL Mode)"
echo "=================================================="

# Check for root
if [ "$EUID" -ne 0 ]; then
  echo "Error: Please run as root (sudo ./install.sh)"
  exit 1
fi

echo "[1/5] Installing Dependencies..."
# Install CUPS and the Zebra driver package (contains the generic ZPL driver)
apt-get update
apt-get install -y cups printer-driver-zebra usbutils

# Add user to lpadmin group
if [ -n "$SUDO_USER" ]; then
    echo "Adding user '$SUDO_USER' to lpadmin group..."
    usermod -a -G lpadmin "$SUDO_USER"
fi

echo "[2/5] Restarting CUPS..."
systemctl restart cups
sleep 2

echo "[3/5] Detecting Printer..."
# Use lpinfo to find USB printers
# Looking for typical Xprinter signatures or just the first USB printer found
# Common Xprinter VIDs: 0x1fc9, 0x20d1. The PPD/INF in the EXE lists many models but generic USB class.

# Get list of USB printer URIs
URIS=$(lpinfo -v | grep "usb://" | awk '{print $2}')

if [ -z "$URIS" ]; then
    echo "No USB printers detected via CUPS!"
    echo "Checking via lsusb..."
    lsusb
    echo ""
    echo "Please ensure the printer is connected and powered on."
    echo "If it is connected, try unplugging and replugging it, then run this script again."
    exit 1
fi

# Select the printer URI
TARGET_URI=""
COUNT=$(echo "$URIS" | wc -l)

if [ "$COUNT" -eq 1 ]; then
    TARGET_URI=$URIS
    echo "Found printer at: $TARGET_URI"
else
    echo "Multiple USB printers found:"
    echo "$URIS"
    # Try to filter for "XP" or "Xprinter" or "Printer"
    TARGET_URI=$(echo "$URIS" | grep -iE "XP|Xprinter|Printer" | head -n 1)

    if [ -z "$TARGET_URI" ]; then
        # If still ambiguous, take the first one
        TARGET_URI=$(echo "$URIS" | head -n 1)
        echo "Warning: Multiple printers found. Auto-selecting the first one: $TARGET_URI"
    else
        echo "Auto-selected likely Xprinter: $TARGET_URI"
    fi
fi

echo "[4/5] Configuring Printer Driver..."
PRINTER_NAME="Xprinter_XP-D362B"

# We use the Generic Zebra ZPL driver because the EXE analysis confirmed ZPL support ("Languages: ... 4 = ZPL").
# This is much more reliable on Linux/ARM than trying to wrap Windows DLLs.
# The driver name in Debian/Raspberry Pi OS is usually "drv:///sample.drv/zebra.ppd" or found via lpinfo.

# Search for the best PPD match
echo "Searching for Zebra ZPL PPD..."
PPD_MATCH=$(lpinfo -m | grep -i "Zebra ZPL Label Printer" | head -n 1 | awk '{print $1}')

if [ -z "$PPD_MATCH" ]; then
    echo "Specific Zebra ZPL driver not found in lpinfo."
    echo "Falling back to generic sample driver..."
    PPD_MATCH="drv:///sample.drv/zebra.ppd"
fi

echo "Selected PPD: $PPD_MATCH"

# Check if printer already exists
if lpstat -p "$PRINTER_NAME" > /dev/null 2>&1; then
    echo "Printer '$PRINTER_NAME' already exists. Reconfiguring..."
    lpadmin -x "$PRINTER_NAME"
fi

# Add the printer
lpadmin -p "$PRINTER_NAME" -E -v "$TARGET_URI" -m "$PPD_MATCH" -o printer-is-shared=false

# Optional: Set default page size to 4x6 labels (common for this printer)
# lpadmin -p "$PRINTER_NAME" -o PageSize=w288h432

echo "[5/5] Installation Complete!"
echo "--------------------------------------------------"
echo "Printer Name : $PRINTER_NAME"
echo "Driver       : Zebra ZPL Label Printer (Emulation)"
echo "URI          : $TARGET_URI"
echo "--------------------------------------------------"
echo "You can manage this printer at: http://localhost:631"
echo ""
echo "To print a test label, run:"
echo "echo \"^XA^FO50,50^ADN,36,20^FDXprinter Setup OK^FS^XZ\" | lpr -P $PRINTER_NAME"
echo "--------------------------------------------------"

exit 0
