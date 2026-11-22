## Auto-Web

AutoWeb is an un-complicated Debian-based web hosting interface.

Its goal is to provide a simple admin interface for anyone who would like to self-host multiple websites as subdomains under the same domain.

It is primarily intended as "hosted-by-a-friend" mass VirtualHost hosting, and can be used by web teachers to set up, in a snap, one web space per student.

AutoWeb is made of a PHP web interface and Ansible playbooks, and powers PHP + MariaDB web environments.

![Administration of the user accounts in AutoWeb](/assets/images/screenshots/admin.png)

## Features

 - Automatic installation and configuration of Apache, PHP (FastCGI), MariaDB, Bind9, phpMyAdmin, SFTP and FTP
 - One subdomain per account (`<login>.<your domain>`), all covered by a wildcard Let's Encrypt certificate
 - PHP 8.2, 8.3, 8.4 and 8.5 installed side by side; each site chooses its own version
 - Accounts created one by one, or in bulk from a CSV file; active accounts can be exported to CSV
 - A chrooted shell (Jailkit) and SFTP access, so users can only see and run things inside their own web space
 - Disk quotas, per-user memory and process limits, and outgoing mail limits
 - Each user can read the access and error logs of their site, without being able to delete or alter them
 - Multiple admins (e.g. teachers) can read the databases of all users
 - Server status panel: CPU, RAM, load, disks

## Limitations

 - User passwords are stored in plain text in the AutoWeb database, so that they can be sent again to users who lost them.
 - Admins have read access to the users' databases, but not to their files or logs.
 - The web interface and the e-mails sent to users are in French only (unless you change the files).
 - AutoWeb expects a dedicated server or virtual container: it takes over the Apache, Bind9 and MariaDB configuration.
