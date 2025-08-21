#!/bin/sh
#
# This script builds, cooks, and packages the game for macOS.
#

# --- IMPORTANT ---
# SET THIS TO YOUR ACTUAL UNREAL ENGINE 5.4 INSTALLATION PATH
UE_ENGINE_PATH="/Users/Shared/Epic Games/UE_5.4"

echo "Building TurboRush for Mac..."
echo "Using Engine Path: $UE_ENGINE_PATH"

# Get the directory of this script to reliably find the .uproject file
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &> /dev/null && pwd)"
PROJECT_FILE_PATH="$SCRIPT_DIR/../../TurboRush.uproject"
ARCHIVE_DIR="$SCRIPT_DIR/../../Saved/Builds"

# Execute the Unreal Automation Tool (UAT) to package the game
"$UE_ENGINE_PATH/Engine/Build/BatchFiles/RunUAT.sh" BuildCookRun -project="$PROJECT_FILE_PATH" 
-noP4 -platform=Mac -clientconfig=Development -cook -allmaps -stage -archive 
-archivedirectory="$ARCHIVE_DIR"

echo "Build complete! Packaged game is in the Saved/Builds/Mac directory."
read -p "Press [Enter] key to continue..."
