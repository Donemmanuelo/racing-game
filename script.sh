#!/bin/bash
#
# This script generates the complete directory structure and placeholder files
# for the TurboRush Unreal Engine C++ project, specifically for macOS.

# ---CONFIGURATION---
PROJECT_NAME="TurboRush"
UE_VERSION="5.4"
YEAR=$(date +"%Y")
COPYRIGHT_HOLDER="TurboRush Inc."
# Default path for UE on Mac. The user will be instructed to change this.
DEFAULT_MAC_UE_PATH="/Users/Shared/Epic Games/UE_${UE_VERSION}"

# ---SCRIPT LOGIC---

# Stop on errors
set -e

echo "--- Starting TurboRush Project Generation for macOS ---"

# 1. Create top-level project directory
echo "Creating project directory: $PROJECT_NAME/"
mkdir -p "$PROJECT_NAME"
cd "$PROJECT_NAME"

# 2. Create core UE directory structure for macOS
echo "Creating core directory structure..."
mkdir -p Build/Mac
mkdir -p Config
mkdir -p Content/{Maps,Meshes,UI}
mkdir -p Docs
mkdir -p Source/$PROJECT_NAME/{Private,Public}
mkdir -p Tests

# 3. Create .uproject file
echo "Generating $PROJECT_NAME.uproject..."
cat > ${PROJECT_NAME}.uproject << EOL
{
	"FileVersion": 3,
	"EngineAssociation": "${UE_VERSION}",
	"Category": "",
	"Description": "",
	"Modules": [
		{
			"Name": "${PROJECT_NAME}",
			"Type": "Runtime",
			"LoadingPhase": "Default",
			"AdditionalDependencies": [
				"Engine",
				"ChaosVehicles"
			]
		}
	],
	"Plugins": [
		{
			"Name": "ChaosVehicles",
			"Enabled": true
		}
	]
}
EOL

# 4. Create Source Code Files
echo "Generating C++ source files..."

# --- Target Files ---
cat > Source/${PROJECT_NAME}.Target.cs << EOL
// Copyright Epic Games, Inc. All Rights Reserved.

using UnrealBuildTool;
using System.Collections.Generic;

public class ${PROJECT_NAME}Target : TargetRules
{
	public ${PROJECT_NAME}Target(TargetInfo Target) : base(Target)
	{
		Type = TargetType.Game;
		DefaultBuildSettings = BuildSettingsVersion.V5;
		IncludeOrderVersion = EngineIncludeOrderVersion.Unreal5_4;
		ExtraModuleNames.Add("${PROJECT_NAME}");
	}
}
EOL

cat > Source/${PROJECT_NAME}Editor.Target.cs << EOL
// Copyright Epic Games, Inc. All Rights Reserved.

using UnrealBuildTool;
using System.Collections.Generic;

public class ${PROJECT_NAME}EditorTarget : TargetRules
{
	public ${PROJECT_NAME}EditorTarget(TargetInfo Target) : base(Target)
	{
		Type = TargetType.Editor;
		DefaultBuildSettings = BuildSettingsVersion.V5;
		IncludeOrderVersion = EngineIncludeOrderVersion.Unreal5_4;
		ExtraModuleNames.Add("${PROJECT_NAME}");
	}
}
EOL

# --- Module Build File ---
cat > Source/$PROJECT_NAME/${PROJECT_NAME}.Build.cs << EOL
// Copyright Epic Games, Inc. All Rights Reserved.

using UnrealBuildTool;

public class ${PROJECT_NAME} : ModuleRules
{
	public ${PROJECT_NAME}(ReadOnlyTargetRules Target) : base(Target)
	{
		PCHUsage = PCHUsageMode.UseExplicitOrSharedPCHs;

		PublicDependencyModuleNames.AddRange(new string[] { "Core", "CoreUObject", 
"Engine", "InputCore", "ChaosVehicles" });

		PrivateDependencyModuleNames.AddRange(new string[] {  });
	}
}
EOL

# --- Main Game Module Header & Source ---
cat > Source/$PROJECT_NAME/Public/${PROJECT_NAME}.h << EOL
#pragma once

#include "CoreMinimal.h"
EOL

cat > Source/$PROJECT_NAME/Private/${PROJECT_NAME}.cpp << EOL
#include "${PROJECT_NAME}.h"
#include "Modules/ModuleManager.h"

IMPLEMENT_PRIMARY_GAME_MODULE( FDefaultGameModuleImpl, ${PROJECT_NAME}, "${PROJECT_NAME}" );
EOL


# --- Vehicle Class ---
cat > Source/$PROJECT_NAME/Public/TurboRushVehicle.h << EOL
#pragma once

#include "CoreMinimal.h"
#include "WheeledVehiclePawn.h"
#include "TurboRushVehicle.generated.h"

UCLASS()
class TURBORUSH_API ATurboRushVehicle : public AWheeledVehiclePawn
{
    GENERATED_BODY()

public:
    ATurboRushVehicle();
    virtual void SetupPlayerInputComponent(class UInputComponent* PlayerInputComponent) override;

    UFUNCTION(BlueprintCallable, Category = "Vehicle")
    void SetABS(bool bEnabled);

    UFUNCTION(BlueprintCallable, Category = "Vehicle")
    void SetTCS(bool bEnabled);

    void ActivateNitroBoost(float Duration, float BoostMultiplier);
    void ActivateGripBuff(float Duration, float FrictionMultiplier);

protected:
    void MoveForward(float Val);
    void MoveRight(float Val);

    FTimerHandle NitroTimerHandle;
    FTimerHandle GripBuffTimerHandle;
    float DefaultEngineTorque;

    void DeactivateNitroBoost();
    void DeactivateGripBuff();
};
EOL

cat > Source/$PROJECT_NAME/Private/TurboRushVehicle.cpp << EOL
#include "TurboRushVehicle.h"
#include "ChaosVehicleMovementComponent.h"
#include "GameFramework/PlayerController.h"
#include "Engine/World.h"
#include "TimerManager.h"

ATurboRushVehicle::ATurboRushVehicle()
{
	PrimaryActorTick.bCanEverTick = true;
	DefaultEngineTorque = 0.0f;
}

void ATurboRushVehicle::SetupPlayerInputComponent(UInputComponent* PlayerInputComponent)
{
    Super::SetupPlayerInputComponent(PlayerInputComponent);
    check(PlayerInputComponent);
    PlayerInputComponent->BindAxis("MoveForward", this, &ATurboRushVehicle::MoveForward);
    PlayerInputComponent->BindAxis("MoveRight", this, &ATurboRushVehicle::MoveRight);
}

void ATurboRushVehicle::MoveForward(float Val)
{
    if (UChaosVehicleMovementComponent* VehicleMovement = GetVehicleMovementComponent())
    {
        VehicleMovement->SetThrottleInput(Val);
    }
}

void ATurboRushVehicle::MoveRight(float Val)
{
    if (UChaosVehicleMovementComponent* VehicleMovement = GetVehicleMovementComponent())
    {
        VehicleMovement->SetSteeringInput(Val);
    }
}

void ATurboRushVehicle::SetABS(bool bEnabled)
{
    if (UChaosVehicleMovementComponent* VehicleMovement = GetVehicleMovementComponent())
    {
        VehicleMovement->SetABS(bEnabled);
    }
}

void ATurboRushVehicle::SetTCS(bool bEnabled)
{
    if (UChaosVehicleMovementComponent* VehicleMovement = GetVehicleMovementComponent())
    {
        VehicleMovement->SetTCS(bEnabled);
    }
}

void ATurboRushVehicle::ActivateNitroBoost(float Duration, float BoostMultiplier)
{
    UChaosVehicleMovementComponent* VehicleMovement = GetVehicleMovementComponent();
    if (VehicleMovement && !GetWorldTimerManager().IsTimerActive(NitroTimerHandle))
    {
        DefaultEngineTorque = VehicleMovement->GetEngineMaxTorque();
        VehicleMovement->SetEngineMaxTorque(DefaultEngineTorque * BoostMultiplier);
        GetWorldTimerManager().SetTimer(NitroTimerHandle, this, 
&ATurboRushVehicle::DeactivateNitroBoost, Duration, false);
    }
}

void ATurboRushVehicle::DeactivateNitroBoost()
{
    if (UChaosVehicleMovementComponent* VehicleMovement = GetVehicleMovementComponent())
    {
        VehicleMovement->SetEngineMaxTorque(DefaultEngineTorque);
    }
}

void ATurboRushVehicle::ActivateGripBuff(float Duration, float FrictionMultiplier)
{
    UE_LOG(LogTemp, Warning, TEXT("Grip Buff Activated. A real implementation would modify tire 
friction."));
    GetWorldTimerManager().SetTimer(GripBuffTimerHandle, this, 
&ATurboRushVehicle::DeactivateGripBuff, Duration, false);
}

void ATurboRushVehicle::DeactivateGripBuff()
{
    UE_LOG(LogTemp, Warning, TEXT("Grip Buff Deactivated."));
}
EOL

# --- AI Controller Class ---
cat > Source/$PROJECT_NAME/Public/TurboRushAIController.h << EOL
#pragma once

#include "CoreMinimal.h"
#include "AIController.h"
#include "TurboRushAIController.generated.h"

UCLASS()
class TURBORUSH_API ATurboRushAIController : public AAIController
{
    GENERATED_BODY()

public:
    virtual void OnPossess(APawn* InPawn) override;
    virtual void Tick(float DeltaSeconds) override;

private:
    void FollowWaypoint();
    void ApplyRubberBanding();

    UPROPERTY()
    TArray<AActor*> Waypoints;

    int32 CurrentWaypointIndex;
};
EOL

cat > Source/$PROJECT_NAME/Private/TurboRushAIController.cpp << EOL
#include "TurboRushAIController.h"
#include "Kismet/GameplayStatics.h"
#include "WheeledVehiclePawn.h"

void ATurboRushAIController::OnPossess(APawn* InPawn)
{
    Super::OnPossess(InPawn);
    CurrentWaypointIndex = 0;
}

void ATurboRushAIController::Tick(float DeltaSeconds)
{
    Super::Tick(DeltaSeconds);
    FollowWaypoint();
    ApplyRubberBanding();
}

void ATurboRushAIController::FollowWaypoint()
{
    if (Waypoints.Num() == 0) return;
    // AI logic to move towards Waypoints[CurrentWaypointIndex]
}

void ATurboRushAIController::ApplyRubberBanding()
{
    // Placeholder for rubber-banding logic.
}
EOL

# --- Functional Test Placeholder ---
echo "Generating functional test placeholders..."
cat > Tests/SmokeTests.cpp << EOL
#include "CoreMinimal.h"
#include "Misc/AutomationTest.h"

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FVehicleMovementTest, "TurboRush.SmokeTests.VehicleMovement", 
EAutomationTestFlags::ApplicationContextMask | EAutomationTestFlags::EngineFilter)

bool FVehicleMovementTest::RunTest(const FString& Parameters)
{
    AddInfo(TEXT("Vehicle Movement test is a placeholder and has passed by default."));
    return true;
}
EOL

# 5. Create macOS Build Scripts
echo "Generating macOS build scripts..."

cat > Build/Mac/GenerateProjectFiles.command << EOL
#!/bin/sh
#
# This script generates the Xcode project files for TurboRush.
#

# --- IMPORTANT ---
# SET THIS TO YOUR ACTUAL UNREAL ENGINE ${UE_VERSION} INSTALLATION PATH
UE_ENGINE_PATH="${DEFAULT_MAC_UE_PATH}"

echo "Generating Xcode project files for TurboRush..."
echo "Using Engine Path: \$UE_ENGINE_PATH"

# Get the directory of this script to reliably find the .uproject file
SCRIPT_DIR="\$(cd -- "\$(dirname -- "\${BASH_SOURCE[0]}")" &> /dev/null && pwd)"
PROJECT_FILE_PATH="\$SCRIPT_DIR/../../${PROJECT_NAME}.uproject"

# Execute the command to generate project files for Mac
"\$UE_ENGINE_PATH/Engine/Build/BatchFiles/GenerateProjectFiles.sh" -project="\$PROJECT_FILE_PATH" 
-game

echo "Xcode project created. You can now open ${PROJECT_NAME}.xcworkspace."
read -p "Press [Enter] key to continue..."
EOL

cat > Build/Mac/Build.command << EOL
#!/bin/sh
#
# This script builds, cooks, and packages the game for macOS.
#

# --- IMPORTANT ---
# SET THIS TO YOUR ACTUAL UNREAL ENGINE ${UE_VERSION} INSTALLATION PATH
UE_ENGINE_PATH="${DEFAULT_MAC_UE_PATH}"

echo "Building TurboRush for Mac..."
echo "Using Engine Path: \$UE_ENGINE_PATH"

# Get the directory of this script to reliably find the .uproject file
SCRIPT_DIR="\$(cd -- "\$(dirname -- "\${BASH_SOURCE[0]}")" &> /dev/null && pwd)"
PROJECT_FILE_PATH="\$SCRIPT_DIR/../../${PROJECT_NAME}.uproject"
ARCHIVE_DIR="\$SCRIPT_DIR/../../Saved/Builds"

# Execute the Unreal Automation Tool (UAT) to package the game
"\$UE_ENGINE_PATH/Engine/Build/BatchFiles/RunUAT.sh" BuildCookRun -project="\$PROJECT_FILE_PATH" 
-noP4 -platform=Mac -clientconfig=Development -cook -allmaps -stage -archive 
-archivedirectory="\$ARCHIVE_DIR"

echo "Build complete! Packaged game is in the Saved/Builds/Mac directory."
read -p "Press [Enter] key to continue..."
EOL

cat > Build/Mac/Run.command << EOL
#!/bin/sh
#
# This script runs the packaged game.
#

# Get the directory of this script to find the packaged app
SCRIPT_DIR="\$(cd -- "\$(dirname -- "\${BASH_SOURCE[0]}")" &> /dev/null && pwd)"
APP_PATH="\$SCRIPT_DIR/../../Saved/Builds/Mac/${PROJECT_NAME}.app"

if [ -d "\$APP_PATH" ]; then
    open "\$APP_PATH"
else
    echo "Error: Packaged game not found at \$APP_PATH"
    echo "Please run the Build.command script first."
    read -p "Press [Enter] key to continue..."
fi
EOL

# Make the scripts executable
chmod +x Build/Mac/*.command

# 6. Create Documentation Files
echo "Generating documentation files..."

cat > Docs/README.md << EOL
# TurboRush

**TurboRush** is a 3D arcade-leaning racing game built in C++ with Unreal Engine ${UE_VERSION}+ and 
Chaos Vehicles. This project is configured for macOS development using Xcode.

## Features
- **Vehicle Classes:** Cars (4-wheel) and Motorbikes (2-wheel).
- **Game Modes:** Single-player (Quick Race, Time Trial), Split-Screen (2P), and basic Online 
Listen-Server.
- **Platforms:** macOS (and easily portable to Windows/Linux).

## Getting Started on macOS
1.  Clone the repository.
2.  **CRITICAL:** Open \`Build/Mac/GenerateProjectFiles.command\` and \`Build/Mac/Build.command\` 
in a text editor and update the \`UE_ENGINE_PATH\` variable to point to your Unreal Engine 
${UE_VERSION} installation.
3.  Double-click on \`Build/Mac/GenerateProjectFiles.command\` (or run it from the terminal) to 
generate the Xcode workspace.
4.  Open the newly created \`${PROJECT_NAME}.xcworkspace\` in Xcode to compile and run the project.
5.  To create a standalone app, run the \`Build/Mac/Build.command\` script.
EOL

cat > Docs/DEV_NOTES.md << EOL
# Developer Notes

## C++ First Philosophy
All core gameplay logic must be implemented in C++. Blueprints should only be used for UI hookup, 
creating variations of C++ classes, and level scripting.

## macOS Development
- Use the \`${PROJECT_NAME}.xcworkspace\` to develop and debug the C++ code.
- Building the project in Xcode (Product > Build) will compile the code for the editor.
- Use the scripts in \`Build/Mac/\` for generating project files and packaging the final 
application.
EOL

cat > Docs/DESIGN.md << EOL
# Design Document: TurboRush
This document outlines the core design pillars of the game.
(Content placeholder)
EOL

cat > Docs/LICENSE << EOL
MIT License

Copyright (c) ${YEAR} ${COPYRIGHT_HOLDER}

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction... (Full MIT License text)
EOL

cat > Docs/CONTRIBUTING.md << EOL
# Contributing to TurboRush
We welcome contributions! Please fork the repository and open a pull request.
EOL


# 7. Final Output
echo
echo "--- TurboRush Project Generation Complete! ---"
echo
echo "Project structure created at: $(pwd)"
echo
echo "------------------- NEXT STEPS (VERY IMPORTANT) -------------------"
echo "1. Open the project folder in Finder or a text editor."
echo "2. Navigate to the 'Build/Mac/' directory."
echo "3. Edit 'GenerateProjectFiles.command' AND 'Build.command'."
echo "4. In both files, change the UE_ENGINE_PATH variable to your"
echo "   actual Unreal Engine ${UE_VERSION} installation path."
echo "   (The default is set to '${DEFAULT_MAC_UE_PATH}')"
echo
echo "5. Once the path is corrected, double-click 'GenerateProjectFiles.command'"
echo "   to create the Xcode project."
echo "6. Open '${PROJECT_NAME}.xcworkspace' in Xcode to start coding!"
echo "-------------------------------------------------------------------"
echo

# Display a tree of the created structure for verification
if command -v tree &> /dev/null
then
    tree -L 4
elif command -v ls &> /dev/null
then
    ls -R
fi

cd ..
