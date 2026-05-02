#!/usr/bin/env bash
# Post-deployment health check
# Usage: ./health-check.sh <app-name> <namespace>

set -euo pipefail

APP_NAME="${1:?Usage: $0 <app-name> <namespace>}"
NAMESPACE="${2:?Usage: $0 <app-name> <namespace>}"
MAX_RETRIES=10
SLEEP_INTERVAL=15

echo "Running health check for $APP_NAME in namespace $NAMESPACE..."

ROUTE=$(oc get route "$APP_NAME" -n "$NAMESPACE" -o jsonpath='{.spec.host}' 2>/dev/null || echo "")

if [[ -z "$ROUTE" ]]; then
  echo "No OpenShift route found. Checking pod status instead..."
  READY=$(oc get deployment "$APP_NAME" -n "$NAMESPACE" \
    -o jsonpath='{.status.readyReplicas}' 2>/dev/null || echo "0")
  if [[ "$READY" -ge 1 ]]; then
    echo "Deployment is healthy. Ready replicas: $READY"
    exit 0
  else
    echo "ERROR: No ready replicas found for $APP_NAME"
    exit 1
  fi
fi

HEALTH_URL="https://${ROUTE}/health"
echo "Health endpoint: $HEALTH_URL"

for attempt in $(seq 1 "$MAX_RETRIES"); do
  HTTP_STATUS=$(curl -sk -o /dev/null -w "%{http_code}" "$HEALTH_URL" || echo "000")
  echo "Attempt $attempt/$MAX_RETRIES — HTTP $HTTP_STATUS"

  if [[ "$HTTP_STATUS" == "200" ]]; then
    echo "Health check PASSED."
    exit 0
  fi

  if [[ "$attempt" -lt "$MAX_RETRIES" ]]; then
    echo "Waiting ${SLEEP_INTERVAL}s before retry..."
    sleep "$SLEEP_INTERVAL"
  fi
done

echo "ERROR: Health check FAILED after $MAX_RETRIES attempts."
oc get pods -n "$NAMESPACE" -l "app=$APP_NAME"
oc logs -n "$NAMESPACE" -l "app=$APP_NAME" --tail=50
exit 1
