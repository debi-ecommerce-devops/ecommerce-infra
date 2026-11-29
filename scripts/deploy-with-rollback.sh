#!/usr/bin/env bash
# ==============================================================================
# Automated Zero-Downtime Deployment & Health-Verified Rollback Script
# Usage: ./scripts/deploy-with-rollback.sh [service-name|all] [image-tag]
# ==============================================================================
set -euo pipefail

NAMESPACE="${NAMESPACE:-ecommerce}"
TARGET_SERVICE="${1:-all}"
IMAGE_TAG="${2:-latest}"
ROLLOUT_TIMEOUT="${ROLLOUT_TIMEOUT:-120s}"
REGISTRY="${REGISTRY:-ghcr.io/debi-ecommerce-devops}"

SERVICES=("users-api" "products-api" "orders-api" "api-gateway" "ecommerce-frontend")

deploy_and_verify() {
  local svc="$1"
  local container_name="$svc"
  if [[ "$svc" == "ecommerce-frontend" ]]; then
    container_name="frontend"
  fi

  echo "------------------------------------------------------------"
  echo "[DEPLOY] Updating ${svc} to ${REGISTRY}/${svc}:${IMAGE_TAG} in namespace '${NAMESPACE}'..."

  # Record current revision before update
  local prev_rev
  prev_rev=$(kubectl rollout history "deployment/${svc}" -n "${NAMESPACE}" | tail -n 1 | awk '{print $1}' || echo "none")
  echo "[INFO] Previous revision: ${prev_rev}"

  kubectl set image "deployment/${svc}" "${container_name}=${REGISTRY}/${svc}:${IMAGE_TAG}" -n "${NAMESPACE}"

  # Wait for zero-downtime RollingUpdate & readiness probes
  if ! kubectl rollout status "deployment/${svc}" -n "${NAMESPACE}" --timeout="${ROLLOUT_TIMEOUT}"; then
    echo "[ERROR] Rollout failed or timed out for ${svc}! Initiating automated rollback..."
    kubectl rollout undo "deployment/${svc}" -n "${NAMESPACE}"
    kubectl rollout status "deployment/${svc}" -n "${NAMESPACE}" --timeout="${ROLLOUT_TIMEOUT}"
    echo "[ROLLED BACK] ${svc} safely restored to previous stable revision."
    return 1
  fi

  echo "[SUCCESS] ${svc} successfully rolled out and passed readiness probes!"
}

echo "[INFO] Applying declarative manifests via Kustomize..."
if [[ -d "k8s-overlays/eks" ]]; then
  if [[ ! -f "k8s-overlays/eks/rds-patch.yaml" ]]; then
    echo "[INFO] Creating placeholder rds-patch.yaml for Kustomize build..."
    cat << 'EOF' > k8s-overlays/eks/rds-patch.yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: ecommerce-config
  namespace: ecommerce
data:
  USERS_DB_HOST: "users-db"
---
apiVersion: v1
kind: Secret
metadata:
  name: ecommerce-secrets
  namespace: ecommerce
stringData:
  POSTGRES_USER: "postgres"
EOF
  fi
  kubectl apply -k k8s-overlays/eks/
else
  kubectl apply -k k8s/
fi

if [[ "${TARGET_SERVICE}" == "all" ]]; then
  for s in "${SERVICES[@]}"; do
    deploy_and_verify "$s"
  done
else
  deploy_and_verify "${TARGET_SERVICE}"
fi

echo "============================================================"
echo "[COMPLETE] All target deployments healthy in '${NAMESPACE}'."
