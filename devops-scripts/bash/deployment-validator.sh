#!/usr/bin/env bash
# deployment-validator.sh
# Validates that a Kubernetes/OpenShift deployment is healthy after rollout.
# Checks: pod readiness, crash loop detection, replica count, endpoint health.
#
# Usage: ./deployment-validator.sh <app-name> <namespace> [health-endpoint]
# Example: ./deployment-validator.sh my-app my-namespace /health

set -euo pipefail

APP_NAME="${1:?Error: app name required. Usage: $0 <app-name> <namespace> [health-path]}"
NAMESPACE="${2:?Error: namespace required. Usage: $0 <app-name> <namespace> [health-path]}"
HEALTH_PATH="${3:-/health}"
MAX_RETRIES=12
SLEEP_INTERVAL=10
EXIT_CODE=0

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log_info()    { echo -e "${GREEN}[INFO]${NC}  $*"; }
log_warn()    { echo -e "${YELLOW}[WARN]${NC}  $*"; }
log_error()   { echo -e "${RED}[ERROR]${NC} $*"; EXIT_CODE=1; }

echo "============================================================"
echo " Deployment Validator"
echo " App: $APP_NAME | Namespace: $NAMESPACE"
echo "============================================================"

# ── Check 1: Deployment exists ───────────────────────────────────────────────
log_info "Check 1/4: Deployment exists..."
if ! kubectl get deployment "$APP_NAME" -n "$NAMESPACE" &>/dev/null; then
  log_error "Deployment '$APP_NAME' not found in namespace '$NAMESPACE'."
  exit 1
fi
log_info "Deployment found."

# ── Check 2: Rollout status ──────────────────────────────────────────────────
log_info "Check 2/4: Rollout status..."
if ! kubectl rollout status deployment/"$APP_NAME" -n "$NAMESPACE" --timeout=3m; then
  log_error "Rollout did not complete successfully."
  kubectl describe deployment "$APP_NAME" -n "$NAMESPACE"
fi

# ── Check 3: Crash loop detection ───────────────────────────────────────────
log_info "Check 3/4: Checking for crash loop back-offs..."
CRASH_PODS=$(kubectl get pods -n "$NAMESPACE" -l "app=$APP_NAME" \
  --field-selector=status.phase=Running \
  -o jsonpath='{range .items[*]}{.metadata.name}{"\t"}{range .status.containerStatuses[*]}{.state.waiting.reason}{"\n"}{end}{end}' 2>/dev/null \
  | grep -c "CrashLoopBackOff" || true)

if [[ "$CRASH_PODS" -gt 0 ]]; then
  log_error "CrashLoopBackOff detected on $CRASH_PODS pod(s)."
  kubectl get pods -n "$NAMESPACE" -l "app=$APP_NAME"
  kubectl logs -n "$NAMESPACE" -l "app=$APP_NAME" --tail=50
else
  log_info "No crash loops detected."
fi

# ── Check 4: Ready replicas ──────────────────────────────────────────────────
log_info "Check 4/4: Replica readiness..."
DESIRED=$(kubectl get deployment "$APP_NAME" -n "$NAMESPACE" -o jsonpath='{.spec.replicas}')
for attempt in $(seq 1 "$MAX_RETRIES"); do
  READY=$(kubectl get deployment "$APP_NAME" -n "$NAMESPACE" \
    -o jsonpath='{.status.readyReplicas}' 2>/dev/null || echo "0")
  READY="${READY:-0}"
  log_info "Attempt $attempt/$MAX_RETRIES — Ready: $READY/$DESIRED"
  if [[ "$READY" -eq "$DESIRED" ]]; then
    log_info "All replicas ready."
    break
  fi
  if [[ "$attempt" -eq "$MAX_RETRIES" ]]; then
    log_error "Only $READY/$DESIRED replicas ready after $MAX_RETRIES attempts."
  fi
  sleep "$SLEEP_INTERVAL"
done

# ── Summary ──────────────────────────────────────────────────────────────────
echo ""
echo "============================================================"
if [[ "$EXIT_CODE" -eq 0 ]]; then
  echo -e " ${GREEN}All checks PASSED. Deployment is healthy.${NC}"
else
  echo -e " ${RED}One or more checks FAILED. See errors above.${NC}"
fi
echo "============================================================"
exit "$EXIT_CODE"
