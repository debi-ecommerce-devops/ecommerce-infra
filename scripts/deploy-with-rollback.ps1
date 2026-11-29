<#
.SYNOPSIS
    Automated Zero-Downtime Deployment & Health-Verified Rollback Script (PowerShell)
.EXAMPLE
    .\scripts\deploy-with-rollback.ps1 -Service "users-api" -ImageTag "v1.0.1"
    .\scripts\deploy-with-rollback.ps1 -Service "all" -ImageTag "latest"
#>
param(
    [string]$Service = "all",
    [string]$ImageTag = "latest",
    [string]$Namespace = "ecommerce",
    [string]$Registry = "ghcr.io/debi-ecommerce-devops",
    [string]$Timeout = "120s"
)

$ErrorActionPreference = "Stop"
$AllServices = @("users-api", "products-api", "orders-api", "api-gateway", "ecommerce-frontend")

function Invoke-DeployAndVerify {
    param([string]$SvcName)

    $ContainerName = if ($SvcName -eq "ecommerce-frontend") { "frontend" } else { $SvcName }
    Write-Host "------------------------------------------------------------" -ForegroundColor Cyan
    Write-Host "[DEPLOY] Updating $SvcName -> $Registry/${SvcName}:$ImageTag in namespace '$Namespace'..." -ForegroundColor Cyan

    kubectl set image "deployment/$SvcName" "${ContainerName}=$Registry/${SvcName}:$ImageTag" -n $Namespace
    kubectl rollout status "deployment/$SvcName" -n $Namespace --timeout=$Timeout

    if ($LASTEXITCODE -ne 0) {
        Write-Host "[ERROR] Rollout failed for $SvcName! Executing automated rollback..." -ForegroundColor Red
        kubectl rollout undo "deployment/$SvcName" -n $Namespace
        kubectl rollout status "deployment/$SvcName" -n $Namespace --timeout=$Timeout
        throw "Deployment of $SvcName failed health checks and was automatically rolled back."
    }

    Write-Host "[SUCCESS] $SvcName passed readiness probes with zero downtime!" -ForegroundColor Green
}

Write-Host "[INFO] Applying Kubernetes base manifests..." -ForegroundColor Yellow
kubectl apply -k k8s/

if ($Service -eq "all") {
    foreach ($s in $AllServices) {
        Invoke-DeployAndVerify -SvcName $s
    }
} else {
    Invoke-DeployAndVerify -SvcName $Service
}
