# Update AutoWeb

All commands are run as `root`.

## Before updating

 - Back up `/opt/autoweb/robot/data` (your configuration), the users' files and their databases.
 - PHP 8.1 and older are no longer installed. If some sites still use them, switch them to PHP 8.2 or newer in the interface before updating.
 - Ansible 15 or later is now required (for the `ansible.mysql` collection). Upgrade it before running the installation:

```bash
/opt/ansible/bin/pip install -U 'ansible>=15' PyMySQL
/opt/ansible/bin/ansible-galaxy collection list ansible.mysql   # must list the collection
```

 - The web interface, its FAQ and the e-mails are now translated, and are **in English by default**. Servers installed before were in French: to keep French, add to `/opt/autoweb/robot/data/config.yml`, before running the installation again:

```yaml
interface_language: "fr"
```

## Procedure

The installation can be run several times: to update, get the new code and run it again.

```bash
cd /opt/autoweb
git pull                                   # or: git checkout <tag>
cd robot
/opt/ansible/bin/ansible-playbook install.yml --check --diff   # preview the changes
/opt/ansible/bin/ansible-playbook install.yml
```

Then read [One-time operations](#one-time-operations) and run those that were never run on this server.

The `-e admin_password=...` parameter is only needed when no admin account exists.

## Database

When the update changes the structure of the AutoWeb database, the installation first saves the database to `/var/backups/autoweb/autoweb-<date>.sql`, then applies the changes. Otherwise, it does not touch the database.

If something goes wrong after an update, restore the backup:

```bash
mariadb autoweb < /var/backups/autoweb/autoweb-<date>.sql
```

On servers installed with an older version, the first run records the existing database as up to date, without changing it, then applies the newer changes.

## Running only a part of the installation (tags)

Use `--tags` to run only a part. For example, after an update of the web interface only:

```bash
/opt/ansible/bin/ansible-playbook install.yml --tags interface
```

| Tag | Content |
|---|---|
| `system` | Memory limits, log rotation |
| `jail` | Users' jail (Jailkit) |
| `dns` | Bind9 |
| `tls` | Let's Encrypt certificates |
| `web` | Apache, PHP, websites |
| `phpmyadmin` | phpMyAdmin |
| `interface` | Web interface: dependencies, configuration, database, first admin, scheduled tasks |
| `sftp` | SFTP and FTP |
| `mail` | Outgoing mail limits |

A tag does not run what it depends on: for example, `--tags interface` expects `web` to have been applied already. When in doubt, run the full installation.

## One-time operations

These operations are needed only once, on servers installed before the update that introduced them. They do nothing on a new installation, and can safely be run again.

### Users' web server logs moved out of their home folder

**Why.** Each site's logs used to be written in the user's `~/logs` folder, which the user could change. If a user deleted this folder, Apache stopped for all sites at its next reload (log rotation does one every night).

The logs are now written in `/var/log/apache2/autoweb/<login>/`, and users see them read-only in `~/logs`. Accounts created or repaired after the update already use the new location. Until this operation is run, other accounts keep the old folder in `~/logs`, and do not see their new logs.

**Command**, after the normal update:

```bash
cd /opt/autoweb/robot
/opt/ansible/bin/ansible-playbook install.yml --tags migrate-user-logs
```

For each account, the old `~/logs` folder is renamed `~/logs-old`, so the user keeps their old logs. Then:

 - active accounts: the website configuration is updated and `~/logs` shows the new logs;
 - inactive accounts: `~/logs` shows the new logs, and the site stays offline.

**Check:**

```bash
findmnt -t none -o TARGET,SOURCE,OPTIONS | grep /logs   # one read-only line per account
systemctl status apache2                                # active (running)
```

### SSH/SFTP port of the users (`sftp_port`)

The SSH/SFTP port of the users is now set by `sftp_port` in the configuration. Without this setting, port 22 is kept, as before: nothing to do.

To use another port, add `sftp_port` to `/opt/autoweb/robot/data/config.yml` (see [Configuration](/configuration)), run the installation again, and open the port in the firewall. The installation stops if the port is already used by another service.

### Empty `/opt/autoweb/data` folder

Older versions created an unused `/opt/autoweb/data` folder (the configuration is in `/opt/autoweb/robot/data`). If it exists and is empty, remove it:

```bash
rmdir /opt/autoweb/data
```
