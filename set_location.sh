#!/bin/bash

# Set emulator location to Tehran
echo "Setting emulator location to Tehran (35.6892, 51.3890)..."
adb emu geo fix 51.3890 35.6892

echo "Location set successfully!"
echo ""
echo "Other locations you can try:"
echo "  Tehran:     ./set_location.sh 51.3890 35.6892"
echo "  Isfahan:    ./set_location.sh 51.6746 32.6546"
echo "  Shiraz:     ./set_location.sh 52.5836 29.5918"
echo "  Mashhad:    ./set_location.sh 59.6056 36.2972"
