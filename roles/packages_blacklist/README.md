# packages_blacklist role

Removes legacy/insecure packages required to be absent by CIS Level 1:

- `telnet-server`
- `rsh-server`
- `tftp-server`
- `talk`
- `vsftpd` (optional; controlled by `packages_blacklist_remove_vsftpd`)

## Rollback

Packages can be reinstalled with `dnf install <name>`; removal is recorded
in `dnf` history (`dnf history undo <id>`).
