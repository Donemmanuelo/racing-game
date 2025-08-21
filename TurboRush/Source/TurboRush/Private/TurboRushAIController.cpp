#include "TurboRushAIController.h"
#include "Kismet/GameplayStatics.h"
#include "WheeledVehiclePawn.h"
#include "ChaosVehicleMovementComponent.h"
#include "Engine/World.h"
#include "Components/StaticMeshComponent.h"

ATurboRushAIController::ATurboRushAIController()
{
    PrimaryActorTick.bCanEverTick = true;
    CurrentWaypointIndex = 0;
}

void ATurboRushAIController::OnPossess(APawn* InPawn)
{
    Super::OnPossess(InPawn);
    CurrentWaypointIndex = 0;
    
    // Find waypoints in the world (assuming they're tagged with "Waypoint")
    UGameplayStatics::GetAllActorsWithTag(GetWorld(), FName("Waypoint"), Waypoints);
    
    UE_LOG(LogTemp, Warning, TEXT("AI Controller possessed vehicle. Found %d waypoints"), Waypoints.Num());
}

void ATurboRushAIController::Tick(float DeltaSeconds)
{
    Super::Tick(DeltaSeconds);
    FollowWaypoint();
    ApplyRubberBanding();
}

void ATurboRushAIController::FollowWaypoint()
{
    if (Waypoints.Num() == 0 || !GetPawn()) return;
    
    AWheeledVehiclePawn* Vehicle = Cast<AWheeledVehiclePawn>(GetPawn());
    if (!Vehicle) return;
    
    UChaosVehicleMovementComponent* VehicleMovement = Vehicle->GetVehicleMovementComponent();
    if (!VehicleMovement) return;
    
    // Get current waypoint
    AActor* CurrentWaypoint = Waypoints[CurrentWaypointIndex];
    if (!CurrentWaypoint) return;
    
    FVector VehicleLocation = Vehicle->GetActorLocation();
    FVector WaypointLocation = CurrentWaypoint->GetActorLocation();
    FVector DirectionToWaypoint = (WaypointLocation - VehicleLocation).GetSafeNormal();
    
    // Calculate distance to waypoint
    float DistanceToWaypoint = FVector::Dist(VehicleLocation, WaypointLocation);
    
    // Check if we're close enough to the waypoint to move to next one
    if (DistanceToWaypoint < 500.0f) // 5 meters
    {
        CurrentWaypointIndex = (CurrentWaypointIndex + 1) % Waypoints.Num();
        return;
    }
    
    // Calculate steering input based on direction to waypoint
    FVector VehicleForward = Vehicle->GetActorForwardVector();
    FVector VehicleRight = Vehicle->GetActorRightVector();
    
    float SteeringInput = FVector::DotProduct(DirectionToWaypoint, VehicleRight);
    SteeringInput = FMath::Clamp(SteeringInput, -1.0f, 1.0f);
    
    // Calculate throttle input - go slower when turning sharply
    float ForwardAlignment = FVector::DotProduct(DirectionToWaypoint, VehicleForward);
    float ThrottleInput = FMath::Clamp(ForwardAlignment, 0.0f, 1.0f);
    
    // Reduce throttle when steering hard
    float SteeringMagnitude = FMath::Abs(SteeringInput);
    ThrottleInput *= (1.0f - SteeringMagnitude * 0.3f);
    
    // Apply inputs to vehicle
    VehicleMovement->SetSteeringInput(SteeringInput);
    VehicleMovement->SetThrottleInput(ThrottleInput);
    
    // Apply brake when going too fast around corners
    float CurrentSpeed = Vehicle->GetVelocity().Size();
    if (CurrentSpeed > 1000.0f && SteeringMagnitude > 0.5f) // 10 m/s and turning
    {
        VehicleMovement->SetBrakeInput(0.3f);
    }
    else
    {
        VehicleMovement->SetBrakeInput(0.0f);
    }
}

void ATurboRushAIController::ApplyRubberBanding()
{
    if (!GetPawn()) return;
    
    // Find the player vehicle for rubber banding reference
    APlayerController* PlayerController = GetWorld()->GetFirstPlayerController();
    if (!PlayerController || !PlayerController->GetPawn()) return;
    
    AWheeledVehiclePawn* PlayerVehicle = Cast<AWheeledVehiclePawn>(PlayerController->GetPawn());
    AWheeledVehiclePawn* AIVehicle = Cast<AWheeledVehiclePawn>(GetPawn());
    
    if (!PlayerVehicle || !AIVehicle) return;
    
    UChaosVehicleMovementComponent* AIMovement = AIVehicle->GetVehicleMovementComponent();
    if (!AIMovement) return;
    
    float DistanceToPlayer = FVector::Dist(AIVehicle->GetActorLocation(), PlayerVehicle->GetActorLocation());
    
    // Rubber banding: AI gets faster when far behind, slower when far ahead
    float SpeedMultiplier = 1.0f;
    
    if (DistanceToPlayer > 3000.0f) // 30 meters behind
    {
        SpeedMultiplier = 1.3f; // 30% speed boost
        UE_LOG(LogTemp, Log, TEXT("AI Rubber Band: Speed boost applied (%.1f)"), SpeedMultiplier);
    }
    else if (DistanceToPlayer < 1000.0f) // 10 meters ahead
    {
        SpeedMultiplier = 0.8f; // 20% speed reduction
        UE_LOG(LogTemp, Log, TEXT("AI Rubber Band: Speed reduction applied (%.1f)"), SpeedMultiplier);
    }
    
    // Apply the rubber band effect by modifying engine max torque
    float DefaultMaxTorque = 500.0f; // Default engine torque (should be configurable)
    AIMovement->SetEngineMaxTorque(DefaultMaxTorque * SpeedMultiplier);
}
