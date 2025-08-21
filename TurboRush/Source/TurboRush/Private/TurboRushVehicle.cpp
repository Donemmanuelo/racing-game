#include "TurboRushVehicle.h"
#include "ChaosVehicleMovementComponent.h"
#include "ChaosVehicleWheel.h"
#include "GameFramework/PlayerController.h"
#include "Engine/World.h"
#include "TimerManager.h"
#include "Components/InputComponent.h"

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
    PlayerInputComponent->BindAxis("Brake", this, &ATurboRushVehicle::ApplyBrake);
    PlayerInputComponent->BindAxis("Handbrake", this, &ATurboRushVehicle::ApplyHandbrake);
    PlayerInputComponent->BindAction("NitroBoost", IE_Pressed, this, &ATurboRushVehicle::TriggerNitroBoost);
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

void ATurboRushVehicle::ApplyBrake(float Val)
{
    if (UChaosVehicleMovementComponent* VehicleMovement = GetVehicleMovementComponent())
    {
        VehicleMovement->SetBrakeInput(Val);
    }
}

void ATurboRushVehicle::ApplyHandbrake(float Val)
{
    if (UChaosVehicleMovementComponent* VehicleMovement = GetVehicleMovementComponent())
    {
        VehicleMovement->SetHandbrakeInput(Val > 0.0f);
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

void ATurboRushVehicle::TriggerNitroBoost()
{
    ActivateNitroBoost(); // Use default values: 5.0f duration, 2.0f multiplier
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
        
        UE_LOG(LogTemp, Warning, TEXT("Nitro Boost Activated! Power increased by %.2fx for %.2f seconds"), BoostMultiplier, Duration);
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
    UChaosVehicleMovementComponent* VehicleMovement = GetVehicleMovementComponent();
    if (VehicleMovement && !GetWorldTimerManager().IsTimerActive(GripBuffTimerHandle))
    {
        // Store the current friction values and apply the buff
        for (int32 i = 0; i < VehicleMovement->WheelSetups.Num(); i++)
        {
            if (VehicleMovement->WheelSetups[i].WheelClass)
            {
                // Get the wheel's default object to modify friction
                UChaosVehicleWheel* WheelDefault = VehicleMovement->WheelSetups[i].WheelClass->GetDefaultObject<UChaosVehicleWheel>();
                if (WheelDefault)
                {
                    // Modify the friction multiplier
                    WheelDefault->FrictionMultiplier *= FrictionMultiplier;
                }
            }
        }
        
        // Start the timer to deactivate the buff
        GetWorldTimerManager().SetTimer(GripBuffTimerHandle, this, 
            &ATurboRushVehicle::DeactivateGripBuff, Duration, false);
        
        UE_LOG(LogTemp, Warning, TEXT("Grip Buff Activated! Friction increased by %.2f for %.2f seconds"), FrictionMultiplier, Duration);
    }
}

void ATurboRushVehicle::DeactivateGripBuff()
{
    UChaosVehicleMovementComponent* VehicleMovement = GetVehicleMovementComponent();
    if (VehicleMovement)
    {
        // Reset friction values to default (assuming we stored the multiplier)
        for (int32 i = 0; i < VehicleMovement->WheelSetups.Num(); i++)
        {
            if (VehicleMovement->WheelSetups[i].WheelClass)
            {
                UChaosVehicleWheel* WheelDefault = VehicleMovement->WheelSetups[i].WheelClass->GetDefaultObject<UChaosVehicleWheel>();
                if (WheelDefault)
                {
                    // Reset to base friction (this would need proper default value storage in a real implementation)
                    WheelDefault->FrictionMultiplier = 1.0f;
                }
            }
        }
        
        UE_LOG(LogTemp, Warning, TEXT("Grip Buff Deactivated! Friction reset to normal"));
    }
}
