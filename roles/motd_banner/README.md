# motd_banner role

Deploys an authorized-use warning to `/etc/motd` and `/etc/issue`
(pre-login banner), as required by CIS benchmark sections 1.6.x.

Variables:

- `motd_banner_organization` - name shown in the banner
- `motd_banner_contact` - contact address for unauthorized-access reports

## Rollback

Remove the files or replace them with your own:

```bash
rm /etc/motd /etc/issue
```
