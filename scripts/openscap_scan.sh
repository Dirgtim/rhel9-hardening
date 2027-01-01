#!/usr/bin/env bash
# OpenSCAP CIS scan wrapper for RHEL 9.
#
# Installs scap-security-guide (with openscap-scanner) if missing, runs an
# oscap XCCDF evaluation against the CIS profile of the RHEL 9 datastream,
# and produces an ARF result file, an HTML report, and a pass-rate summary.
#
# Usage: ./scripts/openscap_scan.sh [output_dir]
# Requires: root privileges (sudo dnf / sudo oscap).

set -euo pipefail

OUTPUT_DIR="${1:-reports/openscap}"
DATASTREAM="/usr/share/xml/scap/scap-security-guide/ssg-rhel9-ds.xml"
PROFILE="xccdf_org.ssgproject.content_profile_cis"
TIMESTAMP="$(date +%Y%m%d-%H%M%S)"
mkdir -p "${OUTPUT_DIR}"

if [[ ${EUID} -ne 0 ]]; then
  echo "ERROR: run this script as root (sudo)." >&2
  exit 1
fi

if ! command -v oscap >/dev/null 2>&1; then
  echo "[*] Installing openscap-scanner..."
  dnf install -y openscap-scanner
fi

if [[ ! -f "${DATASTREAM}" ]]; then
  echo "[*] Installing scap-security-guide..."
  dnf install -y scap-security-guide
fi

if [[ ! -f "${DATASTREAM}" ]]; then
  echo "ERROR: datastream not found at ${DATASTREAM}" >&2
  exit 1
fi

ARF_FILE="${OUTPUT_DIR}/scap-results-${TIMESTAMP}.xml"
HTML_REPORT="${OUTPUT_DIR}/scap-report-${TIMESTAMP}.html"

echo "[*] Evaluating profile: ${PROFILE}"
echo "[*] This can take several minutes on a full CIS profile."

oscap xccdf eval \
  --profile "${PROFILE}" \
  --results-arf "${ARF_FILE}" \
  --report "${HTML_REPORT}" \
  "${DATASTREAM}" || true

# Pass-rate summary from the ARF result file.
total_pass=$(grep -c '<result>pass</result>' "${ARF_FILE}" || true)
total_fail=$(grep -c '<result>fail</result>' "${ARF_FILE}" || true)
total_other=$(grep -Ec '<result>(notchecked|notapplicable|unknown|error|notselected|informational)</result>' "${ARF_FILE}" || true)
total=$(( total_pass + total_fail ))

echo ""
echo "================ OpenSCAP scan summary ================"
echo " Datastream : ${DATASTREAM}"
echo " Profile    : ${PROFILE}"
echo " ARF result : ${ARF_FILE}"
echo " HTML report: ${HTML_REPORT}"
echo " Rules passed : ${total_pass}"
echo " Rules failed : ${total_fail}"
echo " Other states : ${total_other} (notchecked/notapplicable/...)"
if (( total > 0 )); then
  pass_rate=$(( 100 * total_pass / total ))
  echo " Pass rate    : ${pass_rate}% (pass / (pass + fail))"
fi
echo "======================================================="
