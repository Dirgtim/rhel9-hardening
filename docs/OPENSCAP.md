# OpenSCAP - scanning and reading reports

The benchmark alignment of this repository is verified with OpenSCAP and
the SCAP Security Guide content for RHEL 9.

## Install the tooling

On the RHEL 9 target (root):

```bash
dnf install -y openscap-scanner scap-security-guide
```

`scripts/openscap_scan.sh` does this automatically when the packages are
missing.

## Run a scan

```bash
sudo ./scripts/openscap_scan.sh
# or with a custom output directory:
sudo ./scripts/openscap_scan.sh /tmp/openscap
```

The script evaluates the CIS profile of the RHEL 9 datastream:

```
oscap xccdf eval \
  --profile xccdf_org.ssgproject.content_profile_cis \
  --results-arf scap-results-<timestamp>.xml \
  --report scap-report-<timestamp>.html \
  /usr/share/xml/scap/scap-security-guide/ssg-rhel9-ds.xml
```

Outputs:

- `scap-results-<timestamp>.xml` - ARF (Asset Reporting Format) results
- `scap-report-<timestamp>.html` - human-readable HTML report
- a pass-rate summary printed to the console

## Reading the report

Each rule in the HTML report has one of these results:

- `pass` - requirement met
- `fail` - requirement not met; the rule description links to the CIS
  control and shows what needs to change
- `notapplicable` - rule does not apply to this system
- `notchecked` / `error` - the check could not run (usually a missing
  package or probe; rerun after installing `openscap-utils`)

Sort by `fail` first and fix in the order of your risk appetite; the
Level 1 rules matter most for a baseline.

## Before / after workflow

1. Scan the unhardened host (`scan_before`).
2. Run `ansible-playbook -i inventory/hosts.ini playbooks/site.yml`.
3. Reboot if audit rules were deployed immutable (Level 2).
4. Scan again (`scan_after`) and compare pass rates.

`docs/examples/scan_before_illustrative.txt` and
`docs/examples/scan_after_illustrative.txt` show the format of such
outputs. They are **ILLUSTRATIVE SAMPLES**, not scans executed on real
systems.
