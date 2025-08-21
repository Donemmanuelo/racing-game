// Copyright Epic Games, Inc. All Rights Reserved.

using UnrealBuildTool;

public class TurboRush : ModuleRules
{
	public TurboRush(ReadOnlyTargetRules Target) : base(Target)
	{
		PCHUsage = PCHUsageMode.UseExplicitOrSharedPCHs;

		PublicDependencyModuleNames.AddRange(new string[] { "Core", "CoreUObject", 
"Engine", "InputCore", "ChaosVehicles" });

		PrivateDependencyModuleNames.AddRange(new string[] {  });
	}
}
