# Configuration

AutoWeb is configured in `/opt/autoweb/robot/data/config.yml`, created from the commented example `/opt/autoweb/robot/data-example/config.yml` during the [installation](/install).

After changing a setting, run the installation again to apply it (see [Update](/update)):

```bash
cd /opt/autoweb/robot
/opt/ansible/bin/ansible-playbook install.yml
```

## Database accounts

Choose a different, strong password for each account.

| Setting | Description |
|---|---|
| `ansible_mysql_login` | MariaDB user used by Ansible, created at the installation (step 3). |
| `ansible_mysql_password` | Password of this user. |
| `autoweb_mysql_password` | Password of the MariaDB user of the web interface. Created by the installation. |
| `sendmailwrapper_mysql_password` | Password of the MariaDB user of the outgoing mail limiter. Created by the installation. |

## First admin

| Setting | Description |
|---|---|
| `admin_login` | Login of the first admin of the web interface. Lowercase letters and digits only, 32 characters at most. |
| `admin_email` | E-mail address of the first admin. It is also the contact address shown by the outgoing mail limiter. |
| `admin_password` | Leave empty, and give the password when running the installation: `-e admin_password='...'`. It is only needed as long as no admin exists. |

## Web interface

| Setting | Description |
|---|---|
| `interface_language` | Language of the web interface, of its FAQ and of the e-mails sent to users: `en` (English) or `fr` (French). English when the setting is missing. |
| `jobs_retention_days` | How long finished jobs (done or failed) are kept, in days. Jobs to do or running are never deleted. `0`: keep everything. |

## Password reminder form

| Setting | Description |
|---|---|
| `captcha_pubkey` | Google reCAPTCHA site key displayed on the "Password reminder" page. |

## File system and quotas

| Setting | Description |
|---|---|
| `chroot_path` | Root of the users' jail, for example `/data/chroot`. |
| `fs` | Mount point where quotas are enabled, for example `/data`. |
| `quotas_enabled` | `true` to enforce disk quotas. Set to `false` if quotas are not configured on `fs`. |
| `quotas_default` | Disk quota of new accounts, in MiB (`1024` = 1 GiB). It can be changed per account in the interface. |

## Domain, IP and server

| Setting | Description |
|---|---|
| `domain_users` | Domain under which accounts are created, for example `autoweb.example.com`: an account `alice` gets `alice.autoweb.example.com`. The admin interface is served on this domain, and phpMyAdmin on `pma.<domain_users>`. |
| `domain_hostname` | Host name of the server, for example `autoweb.vps.example.com`. |
| `server_ipv4` | Public IPv4 address of the server. |
| `server_ipv6` | Public IPv6 address of the server. May be empty (`""`), but the setting must be present. |
| `sftp_port` | SSH/SFTP port of the users (22 by default). It must not be used by the admin SSH of the server: see [SSH ports](/requirements#ssh-ports). It is shown to users in the e-mails and the FAQ. |

See [Requirements](/requirements) for the DNS delegation these values need.

## Let's Encrypt

| Setting | Description |
|---|---|
| `letsencrypt_email` | E-mail address that receives Let's Encrypt notices, such as certificate expiry. |

## System limits

| Setting | Description |
|---|---|
| `limits_enable` | `true` to limit the memory each user's processes can use. |
| `limits_peruser_memory` | Memory limit per process, in KB (`2097152` = 2 GB). |

## Advanced Apache and PHP settings

| Setting | Description |
|---|---|
| `apache_advanced_enable` | `true` to apply the settings below. |
| `apache_fcgid_max_processes` | Maximum number of PHP processes on the whole server. |
| `apache_fcgid_peruser_min_processes` | Minimum number of PHP processes kept per site. |
| `apache_fcgid_peruser_max_processes` | Maximum number of PHP processes per site. |
| `apache_fcgid_connect_timeout` | Time allowed to start a PHP process, in seconds. |
| `apache_fcgid_max_request_len` | Maximum size of a request, in bytes (`325058560` = 310 MB). Keep it above `post_max_size`. |
| `php_advanced_enable` | `true` to apply `php_settings`. |
| `php_settings` | PHP settings applied to all sites: `memory_limit`, `post_max_size`, `upload_max_filesize`, `display_errors`, `log_errors`, `error_reporting`. |
