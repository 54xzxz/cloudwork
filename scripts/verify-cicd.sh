#!/usr/bin/env bash
set -euo pipefail

NAMESPACE="${1:-default}"
EXPECTED_TAG="${2:-}"

echo "Checking rollout status in namespace: ${NAMESPACE}"
kubectl rollout status deployment/backend -n "${NAMESPACE}" --timeout=180s
kubectl rollout status deployment/frontend -n "${NAMESPACE}" --timeout=180s

echo
echo "Current Deployment images:"
kubectl get deployment backend frontend -n "${NAMESPACE}" \
  -o custom-columns=NAME:.metadata.name,IMAGE:.spec.template.spec.containers[*].image

if [[ -n "${EXPECTED_TAG}" ]]; then
  echo
  echo "Verifying image tag: ${EXPECTED_TAG}"
  images="$(kubectl get deployment backend frontend -n "${NAMESPACE}" -o jsonpath='{range .items[*]}{.spec.template.spec.containers[*].image}{"\n"}{end}')"
  if ! grep -q ":${EXPECTED_TAG}$" <<< "${images}"; then
    echo "Expected tag ${EXPECTED_TAG} was not found in Deployment images." >&2
    echo "${images}" >&2
    exit 1
  fi
fi

echo
echo "Pods after CI/CD rollout:"
kubectl get pods -n "${NAMESPACE}" -o wide
