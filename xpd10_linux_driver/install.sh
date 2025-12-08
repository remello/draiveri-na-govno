#!/bin/bash
# Install script for Xprinter XP-D10 Linux Driver on Raspberry Pi
# This script installs CUPS, copies the raster-tspl filter, and installs the PPD.

set -e

if [ "$EUID" -ne 0 ]; then
  echo "Please run as root"
  exit 1
fi

echo "Installing Xprinter XP-D10 Driver..."

# Install CUPS if not installed
if ! command -v cupsd &> /dev/null; then
    echo "Installing CUPS..."
    apt-get update
    apt-get install -y cups
fi

# Determine Architecture
ARCH=$(uname -m)
FILTER_SRC=""

if [[ "$ARCH" == "aarch64" ]]; then
    echo "Detected aarch64 architecture."
    FILTER_SRC="./filters/aarch64/raster-tspl"
elif [[ "$ARCH" == "armv7l" || "$ARCH" == "armhf" ]]; then
    echo "Detected armv7 architecture."
    FILTER_SRC="./filters/armv7/raster-tspl"
else
    echo "Warning: Architecture $ARCH not explicitly tested. Trying aarch64 filter as fallback or generic setup."
    # Check if we can use one of them?
    # For now default to aarch64 if 64bit, else armv7.
    if [[ "$ARCH" == *"64"* ]]; then
        FILTER_SRC="./filters/aarch64/raster-tspl"
    else
        FILTER_SRC="./filters/armv7/raster-tspl"
    fi
fi

if [ ! -f "$FILTER_SRC" ]; then
    echo "Error: Filter binary not found at $FILTER_SRC"
    exit 1
fi

# Copy filter
FILTER_DEST="/usr/lib/cups/filter/raster-tspl"
echo "Copying filter to $FILTER_DEST..."
cp "$FILTER_SRC" "$FILTER_DEST"
chmod 755 "$FILTER_DEST"
chown root:root "$FILTER_DEST"

# Check permissions/ownership
# Usually cups filters are owned by root.

# Install PPD
PPD_SRC="./XP-D10.ppd"
if [ ! -f "$PPD_SRC" ]; then
    echo "Error: PPD file not found at $PPD_SRC"
    exit 1
fi

# We don't necessarily need to copy the PPD to a specific system dir to use 'lpadmin',
# but it is good practice to put it in /usr/share/cups/model/Xprinter/
mkdir -p /usr/share/cups/model/Xprinter
cp "$PPD_SRC" /usr/share/cups/model/Xprinter/XP-D10.ppd

echo "Restarting CUPS..."
systemctl restart cups

echo "Driver installation complete."
echo ""
echo "You can now add the printer using the web interface at http://localhost:631"
echo "or via command line:"
echo "  lpadmin -p Xprinter_XP-D10 -v <URI> -E -P /usr/share/cups/model/Xprinter/XP-D10.ppd"
echo ""
echo "To find the URI, use: lpinfo -v"
