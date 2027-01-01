# ssh_hardening role

Deploys a validated drop-in configuration for `sshd`
(`/etc/ssh/sshd_config.d/50-hardening.conf`) instead of rewriting the
distribution-managed `sshd_config`.

Controls applied (CIS aligned):

- `PermitRootLogin no`
- `PasswordAuthentication` (defaults to `no`; configurable for break-glass)
- `MaxAuthTries 4`
- `ClientAliveInterval 300`
- `ClientAliveCountMax 2`
- `X11Forwarding no`

Every generated file is validated with `validate: /usr/sbin/sshd -t -f %s`
before activation, so an invalid configuration can never reach disk.

## Rescue / rollback path

1. **Before running:** keep your current SSH session open for the entire
   run. The handler reloads sshd; it never kills established sessions.
2. **If the playbook fails at validation:** nothing was activated - the
   original `sshd_config` is untouched. Fix the variable values and rerun.
3. **If you lose access after a run:** use the console of your hypervisor
   or cloud provider (not SSH) and remove the drop-in:

   ```bash
   mv /etc/ssh/sshd_config.d/50-hardening.conf /root/50-hardening.conf.bak
   systemctl reload sshd
   ```

   Then fix the offending value in `group_vars/all.yml` and rerun the role.
4. **Password authentication note:** if `PasswordAuthentication no` is
   applied before key-based login is verified, create and test a key for
   your account first, or temporarily set
   `ssh_hardening_password_authentication: true`.
