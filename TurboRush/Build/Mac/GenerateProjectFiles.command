#!/bin/sh
#
# This script generates the Xcode project files for TurboRush.
#

# --- IMPORTANT ---
# SET THIS TO YOUR ACTUAL UNREAL ENGINE 5.4 INSTALLATION PATH
UE_ENGINE_PATH="/Users/Shared/Epic Games/UE_5.4"

echo "Generating Xcode project files for TurboRush..."
echo "Using Engine Path: $UE_ENGINE_PATH"

# Get the directory of this script to reliably find the .uproject file
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &> /dev/null && pwd)"
PROJECT_FILE_PATH="$SCRIPT_DIR/../../TurboRush.uproject"

# Execute the command to generate project files for Mac
"$UE_ENGINE_PATH/Engine/Build/BatchFiles/GenerateProjectFiles.sh" -project="$PROJECT_FILE_PATH" 
-game

echo "Xcode project created. You can now open TurboRush.xcworkspace."
read -p "Press [Enter] key to continue..."
