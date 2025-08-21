#!/bin/sh
# Regenerates IDE project files (e.g., for VSCode).
echo "Generating project files for TurboRush..."
/path/to/UE_5.4/Engine/Build/BatchFiles/Linux/GenerateProjectFiles.sh 
-project="$(dirname "$0")/../../TurboRush.uproject" -game
