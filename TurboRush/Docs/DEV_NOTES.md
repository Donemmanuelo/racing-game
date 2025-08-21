# Developer Notes

## C++ First Philosophy
All core gameplay logic must be implemented in C++. Blueprints should only be used for UI hookup, 
creating variations of C++ classes, and level scripting.

## macOS Development
- Use the `TurboRush.xcworkspace` to develop and debug the C++ code.
- Building the project in Xcode (Product > Build) will compile the code for the editor.
- Use the scripts in `Build/Mac/` for generating project files and packaging the final 
application.
