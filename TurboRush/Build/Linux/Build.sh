#!/bin/sh
# Builds the game for Linux (Development configuration).
echo "Building TurboRush for Linux Development..."
/path/to/UE_5.4/Engine/Build/BatchFiles/RunUAT.sh BuildCookRun -project="$(dirname 
"$0")/../../TurboRush.uproject" -noP4 -platform=Linux -clientconfig=Development -cook -allmaps 
-stage -archive -archivedirectory="$(dirname "$0")/../../Saved/Builds"
