# Installing AutoWeb

Before you begin, read the [requirements](/requirements).

All commands are run as `root`.

## 1. Base packages

```bash
apt install git python3-venv mariadb-server mariadb-client quota
```

## 2. Ansible

AutoWeb runs Ansible from a virtual environment in `/opt/ansible`. This path is expected by AutoWeb, do not change it. On Debian 13, `pip` cannot install packages outside a virtual environment.

Ansible 15 or later is needed, for the `ansible.mysql` collection, which the Debian `ansible` package does not include.

```bash
python3 -m venv /opt/ansible
/opt/ansible/bin/pip install 'ansible>=15' PyMySQL
```

## 3. MariaDB

Secure the installation, then open the MariaDB client:

```bash
mariadb-secure-installation
mariadb
```

In the client, create the user Ansible will use. Replace `...` with a strong password: you will write the same login and password in the configuration (`ansible_mysql_login` and `ansible_mysql_password`, step 6).

```sql
CREATE USER 'ansible'@'localhost' IDENTIFIED BY '...';
GRANT ALL PRIVILEGES ON *.* TO 'ansible'@'localhost' WITH GRANT OPTION;
```

## 4. Quotas

In `/etc/fstab`, add the `usrquota` option to the partition that holds the users' files (`/data` by default), for example:

```
UUID=...  /data  ext4  defaults,usrquota  0  2
```

Then enable the quotas:

```bash
mount -o remount /data
quotacheck -cum /data
quotaon -a
```

If you do not want quotas, skip this step and set `quotas_enabled: false` in the configuration.

## 5. Get AutoWeb

```bash
git clone https://github.com/auto-web/autoweb.git /opt/autoweb
```

## 6. Configuration

```bash
cp -r /opt/autoweb/robot/data-example /opt/autoweb/robot/data
editor /opt/autoweb/robot/data/config.yml
```

Each setting is described in the [configuration reference](/configuration). At least, set the domain, hostname, IP addresses, e-mail addresses and all the passwords.

Check `sftp_port`, the SSH/SFTP port of the users: with the default value (22), the admin SSH of the server must already listen on another port (see [SSH ports](/requirements#ssh-ports)).

Choose the language of the web interface, of its FAQ and of the e-mails with `interface_language`: `en` for English (the default), `fr` for French.

The first admin account of the web interface is created from `admin_login` and `admin_email`. Leave `admin_password` empty: you will type this password at the next step, so that it is not stored on disk.

The `robot/data/` folder contains passwords: the installation makes it readable by `root` only.

## 7. Installation

```bash
cd /opt/autoweb/robot
read -rs ADMIN_PASSWORD   # type the first admin's password; it is not kept in the shell history
/opt/ansible/bin/ansible-playbook install.yml -e admin_password="$ADMIN_PASSWORD"
unset ADMIN_PASSWORD
```

The installation sets up:

 - Apache, PHP 8.2 to 8.5, and the users' chroot (jail);
 - Bind9 (DNS) and the wildcard Let's Encrypt certificate;
 - phpMyAdmin, SFTP and FTP, and the outgoing mail limits;
 - the web interface, its database, and the first admin account;
 - the scheduled tasks that apply the actions requested in the interface (every minute) and update the quotas (every 10 minutes).

If the admin password is missing, or if `admin_login` or `admin_email` is invalid, the installation stops with a message explaining what to fix.

## After the installation

 - Admin interface: `https://<domain_users>/admin.php`, log in with `admin_login` and the password you typed.
 - phpMyAdmin: `https://pma.<domain_users>`.

You can now create accounts: see [Usage](/usage).

## Troubleshooting

 - The installation can be run again safely: fix the configuration and re-run the same command.
 - If the installation stops because the `sftp_port` port is already used, move the admin SSH to another port or choose another `sftp_port` (see [SSH ports](/requirements#ssh-ports)).
 - If a site does not answer, check the services: `systemctl status apache2 named mariadb`.
 - If the Let's Encrypt certificate cannot be obtained, check that the DNS delegation is in place (see [requirements](/requirements)): `dig NS <domain_users>` must return your server.
