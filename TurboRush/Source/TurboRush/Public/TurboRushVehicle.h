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

    void ActivateNitroBoost(float Duration = 5.0f, float BoostMultiplier = 2.0f);
    void ActivateGripBuff(float Duration, float FrictionMultiplier);

    UFUNCTION(BlueprintCallable, Category = "Vehicle")
    void TriggerNitroBoost(); // Input wrapper function

protected:
    void MoveForward(float Val);
    void MoveRight(float Val);
    void ApplyBrake(float Val);
    void ApplyHandbrake(float Val);

    FTimerHandle NitroTimerHandle;
    FTimerHandle GripBuffTimerHandle;
    float DefaultEngineTorque;

    void DeactivateNitroBoost();
    void DeactivateGripBuff();
};
