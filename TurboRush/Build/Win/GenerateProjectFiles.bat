@echo off
rem Regenerates the Visual Studio solution file for the project.
rem Assumes UE engine environment variable or path is set up.
echo Generating project files for TurboRush...
UnrealBuildTool.exe -projectfiles -project="%~dp0..\..\TurboRush.uproject" -game -rocket 
-progress
pause
