#pragma once

#include "CoreMinimal.h"
#include "AIController.h"
#include "TurboRushAIController.generated.h"

UCLASS()
class TURBORUSH_API ATurboRushAIController : public AAIController
{
    GENERATED_BODY()

public:
    ATurboRushAIController();
    virtual void OnPossess(APawn* InPawn) override;
    virtual void Tick(float DeltaSeconds) override;

private:
    void FollowWaypoint();
    void ApplyRubberBanding();

    UPROPERTY()
    TArray<AActor*> Waypoints;

    int32 CurrentWaypointIndex;
};
