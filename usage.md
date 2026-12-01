# Usage

The web interface is served on `https://<domain_users>`, for example `https://autoweb.example.com`. Its home page links to the user tools, the administration, phpMyAdmin, the password reminder and a FAQ.

![Home page of the web interface](/assets/images/screenshots/en/home.png)

The labels in bold below are those of the interface in English (`interface_language`).

Actions requested in the interface (creating an account, changing a password…) are queued, then applied by AutoWeb within about a minute.

## For administrators

Open `https://<domain_users>/admin.php` and log in with an admin account.

### Accounts list

The administration page shows the server status (CPU, RAM, load, uptime and disk usage), then a table of the accounts (**Users**): name, description, e-mail, login, password (hidden until you show it), PHP version, quota usage and status.

Above the table:

 - a search field, on the name, e-mail, login or description (case and accents are ignored);
 - a status filter: **Active accounts** (the default, with the accounts being created), **Inactive accounts**, **Accounts being created** or **All the statuses**;
 - a PHP version filter;
 - **Quota exceeded**, to show only the accounts over their quota;
 - **Columns**, to choose the columns shown. The choice is kept in your browser between visits.

Click a column header to sort the table, and click it again to reverse the order. The quota bar turns red from 90 % of the quota, and a warning icon shows an exceeded quota.

![Administration page: server status and accounts table](/assets/images/screenshots/en/admin-stats.png)

For each active account:

 - **Edit**: open the account page (see below).
 - **Repair**: apply the account setup again (website, jail, database, logs). Use it when a site no longer works, for example after the user broke their folders. **Repair all the accounts** does the same for every account.
 - **Disable**: put the site offline. Files and databases are kept.

Inactive accounts are in the same table (status filter **Inactive accounts** or **All the statuses**), with a **Reactivate** button.

A new account stays **Being created** until the robot has really created it on the server. If the creation failed, **Start the creation again** starts it again for this account, and **Start the pending creations again**, above the table, for all the accounts being created.

### Creating accounts

Click **Create an account**, then either:

 - fill in the first name, last name, e-mail and description of one person;
 - or upload a CSV file to create many accounts at once. Download `model.csv` from the same page and fill it in. Keep its first line unchanged: `first_name,last_name,email,description`.

![Creating accounts, from a CSV file or by hand](/assets/images/screenshots/en/newuser.png)

If a line is invalid (missing first or last name, invalid or already used e-mail), no account is created: the errors are shown line by line, so that you can fix the file and try again.

AutoWeb generates the login, the subdomain, the database and the passwords. Each e-mail address can only be used once, and logins reserved by the server (`root`, `mysql`, `ansible`…, and existing system users) are never given. New accounts get the default quota (`quotas_default`) and PHP 8.2.

### Account page

 - See the site address and the disk usage.
 - Change the disk quota (admins only).
 - Change the PHP version of the site: 8.2, 8.3, 8.4 or 8.5.
 - Send the access details to the user by e-mail.
 - Change the password: a new password is generated and e-mailed to the user. It also changes the database password.

![Account page, as seen by an admin](/assets/images/screenshots/en/account.png)

### Export

**Export (except admins and inactive accounts)** downloads a CSV file of the active accounts. Admin accounts and inactive accounts are not included.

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

From the home page, **User tools** (log in with the account login and password) lets users:

 - change the PHP version of their site;
 - get their access details again by e-mail;
 - change their password (the new one is sent by e-mail).

![User tools: the account page, as seen by the user](/assets/images/screenshots/en/user-tools.png)

Users who lost their password can also use **Password reminder** on the home page, with their e-mail address.

![Password reminder](/assets/images/screenshots/en/password.png)
