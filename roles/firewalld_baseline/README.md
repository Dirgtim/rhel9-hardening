# firewalld_baseline role

Ensures `firewalld` is installed, enabled, and running, with a deny-by-
default posture: the configured zone allows only SSH plus whatever you
explicitly add via `firewalld_allowed_services` and
`firewalld_allowed_ports`.

## Variables

| Variable                            | Default      | Notes                                   |
| ----------------------------------- | ------------ | --------------------------------------- |
| `firewalld_baseline_default_zone`   | `public`     | Zone used for all rules                 |
| `firewalld_baseline_allowed_services`| `["ssh"]`   | Baseline allow list                     |
| `firewalld_baseline_allowed_ports`  | `[]`         | List of `{port, protocol}` entries      |

## Rollback

Rules are added through the firewalld permanent configuration. To revert:

```bash
firewall-cmd --permanent --remove-service=<service>
firewall-cmd --reload
```

or remove the role from the play and restore your own zone configuration.
