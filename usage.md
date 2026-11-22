# Usage

The web interface is served on `https://<domain_users>`, for example `https://autoweb.example.com`. Its home page links to the user tools, the administration, phpMyAdmin, the password reminder and a FAQ.

The interface is in French: the labels shown in the interface are given below in parentheses.

Actions requested in the interface (creating an account, changing a password…) are queued, then applied by AutoWeb within about a minute.

## For administrators

Open `https://<domain_users>/admin.php` and log in with an admin account.

### Accounts list

The administration page lists active and inactive accounts, with their login and password (hidden until you show them). It also shows the server status: CPU, RAM, load, uptime and disk usage.

For each active account:

 - **Modify** (*Modifier*): open the account page (see below).
 - **Repair** (*Réparer*): apply the account setup again (website, jail, database, logs). Use it when a site no longer works, for example after the user broke their folders. **Repair all accounts** (*Réparer tous les comptes*) does the same for every account.
 - **Deactivate** (*Désactiver*): put the site offline. Files and databases are kept.

Inactive accounts can be **reactivated** (*Réactiver*).

### Creating accounts

Click **Create an account** (*Créer un compte*), then either:

 - fill in the first name, last name, e-mail and description of one person;
 - or upload a CSV file to create many accounts at once. Download `model.csv` from the same page and fill it in. Keep its first line unchanged: `first_name,last_name,email,description`.

AutoWeb generates the login, the subdomain, the database and the passwords. Each e-mail address can only be used once. New accounts get the default quota (`quotas_default`) and PHP 8.2.

### Account page

 - See the site address and the disk usage.
 - Change the disk quota (admins only).
 - Change the PHP version of the site: 8.2, 8.3, 8.4 or 8.5.
 - Send the access details to the user by e-mail.
 - Change the password: a new password is generated and e-mailed to the user. It also changes the database password.

### Export

**Export** (*Exporter*) downloads a CSV file of the active accounts. Admin accounts and inactive accounts are not included.

## For users

Each account has the following. An admin sends the access details to the user from the account page (accounts are not e-mailed automatically when created).

 - their website: `https://<login>.<domain_users>`;
 - an SFTP access (host `<domain_users>`, port `sftp_port`, 22 by default) with their login and password;
 - a MariaDB database, also reachable with phpMyAdmin on `https://pma.<domain_users>`.

When connected with SFTP or SSH, users are in a restricted environment (jail): they only see their own web space, and can run usual commands there.

### Folders

| Folder | Content |
|---|---|
| `www/` | The website: files put here are served on `https://<login>.<domain_users>`. Do not delete or replace this folder. |
| `tmp/` | Temporary files: uploads and PHP sessions. It is never emptied automatically and counts in the quota: clean it if the quota is exceeded. |
| `logs/` | `access.log` and `error.log` of the site. Read-only: logs cannot be deleted or changed. |

### User tools

From the home page, **User tools** (*Outils Utilisateur*) (log in with the account login and password) lets users:

 - change the PHP version of their site;
 - get their access details again by e-mail;
 - change their password (the new one is sent by e-mail).

Users who lost their password can also use **Send my password again** (*Renvoi du mot de passe*) on the home page, with their e-mail address.
