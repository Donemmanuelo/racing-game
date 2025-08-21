#!/bin/sh
#
# This script runs the packaged game.
#

# Get the directory of this script to find the packaged app
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &> /dev/null && pwd)"
APP_PATH="$SCRIPT_DIR/../../Saved/Builds/Mac/TurboRush.app"

if [ -d "$APP_PATH" ]; then
    open "$APP_PATH"
else
    echo "Error: Packaged game not found at $APP_PATH"
    echo "Please run the Build.command script first."
    read -p "Press [Enter] key to continue..."
fi
