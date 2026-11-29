<#
.SYNOPSIS  Deploys the platform to the EKS cluster created by Terraform.
.EXAMPLE   .\scripts\deploy-eks.ps1
#>
param([string]$Region = "us-east-1")
$ErrorActionPreference = "Stop"
$root = Split-Path $PSScriptRoot -Parent
$tf   = Join-Path $root "terraform"

function Get-TfVar($name) {
  $line = Select-String -Path (Join-Path $tf "terraform.tfvars") -Pattern "^\s*$name\s*=" | Select-Object -First 1
  return ($line.Line -split "=",2)[1].Trim().Trim('"')
}

$cluster = terraform "-chdir=$tf" output -raw eks_cluster_name
$pgHost  = terraform "-chdir=$tf" output -raw users_postgres_rds_endpoint
$myHost  = terraform "-chdir=$tf" output -raw products_mysql_rds_endpoint

Write-Host "[1/5] Configuring kubectl for $cluster" -ForegroundColor Cyan
aws eks update-kubeconfig --region $Region --name $cluster

Write-Host "[2/5] Installing NGINX Ingress Controller (AWS NLB)" -ForegroundColor Cyan
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/controller-v1.12.1/deploy/static/provider/aws/deploy.yaml

Write-Host "[3/5] Generating RDS patch (endpoints + credentials)" -ForegroundColor Cyan
@"
apiVersion: v1
kind: ConfigMap
metadata:
  name: ecommerce-config
  namespace: ecommerce
data:
  USERS_DB_HOST: "$pgHost"
  PRODUCTS_DB_HOST: "$myHost"
  PRODUCTS_DB_USER: "$(Get-TfVar 'mysql_master_username')"
---
apiVersion: v1
kind: Secret
metadata:
  name: ecommerce-secrets
  namespace: ecommerce
stringData:
  POSTGRES_USER: "$(Get-TfVar 'postgres_master_username')"
  POSTGRES_PASSWORD: "$(Get-TfVar 'postgres_master_password')"
  MYSQL_ROOT_PASSWORD: "$(Get-TfVar 'mysql_master_password')"
"@ | Set-Content (Join-Path $root "k8s-overlays\eks\rds-patch.yaml") -Encoding utf8

Write-Host "[4/5] Applying manifests" -ForegroundColor Cyan
kubectl rollout status deployment/ingress-nginx-controller -n ingress-nginx --timeout=180s
kubectl apply -k (Join-Path $root "k8s-overlays\eks")

Write-Host "[5/5] Waiting for workloads" -ForegroundColor Cyan
foreach ($d in "users-api","products-api","orders-api","api-gateway","ecommerce-frontend") {
  kubectl rollout status deployment/$d -n ecommerce --timeout=300s
}
$lb = kubectl get svc ingress-nginx-controller -n ingress-nginx -o jsonpath="{.status.loadBalancer.ingress[0].hostname}"
Write-Host "`nStore URL: http://$lb" -ForegroundColor Green

