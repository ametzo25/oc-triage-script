#!/usr/bin/env bash
set -euo pipefail

# Usage: ./oc-triage.sh <namespace> [output-file]
NAMESPACE="${1:-}"
if [[ -z "${NAMESPACE}" ]]; then
  echo "Usage: $0 <namespace> [output-file]"
  exit 1
fi

TIMESTAMP="$(date -u +%Y%m%d-%H%M%SZ)"
OUTPUT="${2:-triage-${NAMESPACE}-${TIMESTAMP}.md}"

if ! command -v oc >/dev/null 2>&1; then
  echo "Error: 'oc' CLI is not installed or not in PATH."
  exit 1
fi

if ! oc get namespace "${NAMESPACE}" >/dev/null 2>&1; then
  echo "Error: Namespace '${NAMESPACE}' not found or access denied."
  exit 1
fi

{
  echo "# OpenShift Triage Report — \`${NAMESPACE}\`"
  echo ""
  echo "- **Generated (UTC):** ${TIMESTAMP}"
  echo "- **Cluster:** $(oc whoami --show-server 2>/dev/null || echo 'unknown')"
  echo "- **User:** $(oc whoami 2>/dev/null || echo 'unknown')"
  echo ""

  echo "## 1. Unhealthy Pods (not Running or Completed)"
  echo '```text'
  oc get pods -n "${NAMESPACE}" --field-selector=status.phase!=Running,status.phase!=Succeeded 2>&1 || true
  echo '```'
  echo ""

  echo "## 2. Pods with Restarts"
  echo '```text'
  oc get pods -n "${NAMESPACE}" -o custom-columns='NAME:.metadata.name,PHASE:.status.phase,RESTARTS:.status.containerStatuses[*].restartCount,NODE:.spec.nodeName' 2>&1 || true
  echo '```'
  echo ""

  echo "## 3. Recent Warning Events (last 20)"
  echo '```text'
  oc get events -n "${NAMESPACE}" --field-selector type=Warning --sort-by='.lastTimestamp' 2>&1 | tail -n 20 || true
  echo '```'
  echo ""

  echo "## 4. Routes & Endpoints"
  echo '```text'
  oc get routes -n "${NAMESPACE}" 2>&1 || true
  echo "---"
  oc get endpoints -n "${NAMESPACE}" 2>&1 || true
  echo '```'
  echo ""

  echo "## 5. Resource Quotas & Top Pods"
  echo '```text'
  oc get resourcequota -n "${NAMESPACE}" 2>&1 || true
  echo "---"
  oc adm top pods -n "${NAMESPACE}" 2>&1 || echo "Metrics API unavailable."
  echo '```'
  echo ""

  echo "## 6. Logs from Failing Pods (last 30 lines)"
  FAILING_PODS="$(oc get pods -n "${NAMESPACE}" --no-headers 2>/dev/null | awk '$3 !~ /Running|Completed/ {print $1}' || true)"
  if [[ -n "${FAILING_PODS}" ]]; then
    for pod in ${FAILING_PODS}; do
      echo "### Pod: \`${pod}\`"
      echo '```text'
      oc logs "${pod}" -n "${NAMESPACE}" --tail=30 2>&1 || true
      echo '```'
    done
  else
    echo "No failing pods detected."
  fi
} > "${OUTPUT}"

echo "Triage report saved to: ${OUTPUT}"
