# Red Hat Insights integration

Red Hat Insights is part of a Red Hat subscription (Red Hat Enterprise
Linux, Red Hat Satellite, or the Red Hat Hybrid Cloud Console). It is a
hosted service: your registered RHEL systems are analyzed by Red Hat,
and Advisor recommendations are generated for the detected issues.

This repository does **not** ship a Insights account or subscription and
does not fabricate its outputs. It provides the framework to apply
Advisor-generated remediation playbooks in a controlled way.

## The story: detect, generate, apply, verify

```
+----------------+     +----------------------+     +-------------------+
| Red Hat Insights|    | Advisor remediation  |     | This repository   |
| (Hybrid Cloud  | -->| playbook (reviewed!) | --> | insights_remedia- |
| Console)       |     | exported to          |     | tion.yml via      |
| Advisor detect |     | playbooks/insights/  |     | remediate_from_   |
+----------------+     +----------------------+     | insights.sh       |
                                                     +---------+---------+
                                                               |
                                                               v
                                                   +-------------------+
                                                   | Verify: rerun the |
                                                   | scan / re-check   |
                                                   | Advisor findings  |
                                                   +-------------------+
```

1. **Detect** - Insights Advisor analyzes the registered host and
   reports recommendations with severity and risk.
2. **Generate** - for a recommendation, Advisor can generate a
   remediation playbook.
3. **Apply** - use this repository:

   ```bash
   ./scripts/remediate_from_insights.sh <remediation-id> <host-pattern>
   ```

   The script exports the playbook, requires you to review it, runs
   `ansible-playbook --check --diff` first, and applies only after an
   explicit confirmation. It stages playbooks into `playbooks/insights/`,
   which is git-ignored because the files are generated per environment.

   Alternatively, drop reviewed playbooks into `playbooks/insights/` and
   run:

   ```bash
   ansible-playbook -i inventory/hosts.ini playbooks/insights_remediation.yml
   ```

4. **Verify** - confirm the fix in Advisor and/or rerun
   `scripts/openscap_scan.sh`.

## Honest limitations

- Insights itself requires an active Red Hat subscription and
  registered systems (`insights-client`); this repository cannot provide
  that.
- Advisor-generated playbooks are machine-generated. Always review them
  before execution; the script enforces a review prompt and a dry run,
  but only a human can decide whether every task is appropriate for
  your environment.
- The integration here is documented as a framework, not an automated
  pipeline: no credential handling, no silent auto-remediation.
