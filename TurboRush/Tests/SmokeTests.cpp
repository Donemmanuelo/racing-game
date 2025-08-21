#include "CoreMinimal.h"
#include "Misc/AutomationTest.h"

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FVehicleMovementTest, "TurboRush.SmokeTests.VehicleMovement", 
EAutomationTestFlags::ApplicationContextMask | EAutomationTestFlags::EngineFilter)

bool FVehicleMovementTest::RunTest(const FString& Parameters)
{
    AddInfo(TEXT("Vehicle Movement test is a placeholder and has passed by default."));
    return true;
}
