@echo off
rem Builds the game for Windows (Development configuration).
echo Building TurboRush for Win64 Development...
RunUAT.bat BuildCookRun -project="%~dp0..\..\TurboRush.uproject" -noP4 -platform=Win64 
-clientconfig=Development -cook -allmaps -stage -archive 
-archivedirectory="%~dp0..\..\Saved\Builds"
pause
