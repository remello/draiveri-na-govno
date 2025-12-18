#!/bin/bash
# Install script for Xprinter drivers (XP-D10/D11/D36x/etc) on Linux
# This script installs Zebra driver (which these printers emulate) and sets up the printer.

# Check if running as root
if [ "$EUID" -ne 0 ]; then
  echo "Please run as root"
  exit 1
fi

echo "Installing Zebra printer drivers..."
apt-get update
apt-get install -y printer-driver-zebra cups

# Restart CUPS to ensure new drivers are loaded
systemctl restart cups

echo "Driver installation complete."
echo "You can now add your printer using the CUPS web interface (http://localhost:631) or via command line."
echo "Select 'Zebra' as the manufacturer and 'Zebra ZPL Label Printer' as the model."
echo "For XP-D10/D11/D36x series, 'Zebra ZPL Label Printer' usually works best."
