#!/usr/bin/env bash
# Red Hat Insights Advisor remediation template.
#
# Pulls an Advisor-generated remediation playbook for a remediation ID,
# stages it into playbooks/insights/ (git-ignored), then runs it with
# ansible-playbook --check first and applies it only after explicit
# confirmation.
#
# Requirements:
#   - insights-client installed and registered on the target host
#     (requires an active Red Hat subscription)
#   - ansible-playbook on the controller
#
# Usage: ./scripts/remediate_from_insights.sh <remediation-id> [host-pattern]
#   <remediation-id>  e.g. 4f8c1e2a-... from Insights Advisor
#   [host-pattern]    ansible host pattern (default: all)

set -euo pipefail

REMEDIATION_ID="${1:?Usage: $0 <remediation-id> [host-pattern]}"
HOST_PATTERN="${2:-all}"
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
STAGING_DIR="${REPO_ROOT}/playbooks/insights"
PLAYBOOK_FILE="${STAGING_DIR}/${REMEDIATION_ID}.yml"

if ! command -v insights-client >/dev/null 2>&1; then
  echo "ERROR: insights-client is not installed on this machine." >&2
  echo "Install it on the target host: dnf install insights-client" >&2
  exit 1
fi

mkdir -p "${STAGING_DIR}"

echo "[*] Exporting remediation playbook ${REMEDIATION_ID} from Insights..."
# Adjust this command to your environment (direct Insights API, Satellite,
# or a pre-downloaded file). insights-client prints the playbook for review.
insights-client --display-remediation "${REMEDIATION_ID}" > "${PLAYBOOK_FILE}"

if [[ ! -s "${PLAYBOOK_FILE}" ]]; then
  echo "ERROR: exported playbook is empty; check the remediation ID." >&2
  exit 1
fi

echo "[*] REVIEW REQUIRED: ${PLAYBOOK_FILE}"
echo "    Advisor-generated playbooks change system state. Read every task"
echo "    and remove anything you do not want applied before continuing."
read -r -p "Type 'reviewed' to continue with a dry-run: " answer
if [[ "${answer}" != "reviewed" ]]; then
  echo "Aborted. Remove ${PLAYBOOK_FILE} if you do not want it staged."
  exit 1
fi

echo "[*] Dry run (ansible-playbook --check --diff) against '${HOST_PATTERN}'..."
cd "${REPO_ROOT}"
ansible-playbook --check --diff -i inventory/hosts.ini \
  --limit "${HOST_PATTERN}" "${PLAYBOOK_FILE}"

read -r -p "Apply the remediation for real? Type 'apply': " answer
if [[ "${answer}" != "apply" ]]; then
  echo "Dry run passed but changes were NOT applied."
  exit 0
fi

echo "[*] Applying remediation..."
ansible-playbook -i inventory/hosts.ini --limit "${HOST_PATTERN}" "${PLAYBOOK_FILE}"

echo "[*] Done. Verify the fix in Insights Advisor (or rerun"
echo "    scripts/openscap_scan.sh) and archive ${PLAYBOOK_FILE}."
