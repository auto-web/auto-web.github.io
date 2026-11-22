# Requirements

## Debian 13 (trixie)

AutoWeb is tightly coupled with the configuration of Debian packages.

Start with a blank **Debian 13 (trixie)** server: this is the version AutoWeb is installed and tested on. Other Debian releases may work, but are not tested.

All the commands in this documentation are run as `root`.

## Partitions and disks

Ideally, the disks should be partitioned as follows:

 - `/`: the root filesystem.
 - `/data`: a partition or disk that holds all the users' files. Quotas will be enabled on it. Any other mount point can be used, as long as it is set in the configuration (`fs`).
 - `/var`: a partition or disk that holds variable data: MariaDB databases, the users' web server logs (`/var/log/apache2/autoweb/`) and the backups of the AutoWeb database (`/var/backups/autoweb/`).

## Domain name and DNS

AutoWeb creates one subdomain per account under a single domain, for example `alice.autoweb.example.com` under `autoweb.example.com`.

The server is the DNS server of this domain: AutoWeb installs Bind9 and adds a record for each new account. It also uses this DNS server to obtain a wildcard Let's Encrypt certificate (`*.autoweb.example.com`).

At your DNS provider, in the parent zone (`example.com`), delegate the domain to your server:

```
autoweb.example.com.          NS    autoweb.vps.example.com.
autoweb.vps.example.com.      A     <server IPv4>
autoweb.vps.example.com.      AAAA  <server IPv6, if any>
```

`autoweb.example.com` is the `domain_users` setting, and `autoweb.vps.example.com` is the `domain_hostname` setting (see [Configuration](/configuration)).

## SSH ports

Users connect with SSH and SFTP to a dedicated, chrooted SSH server (service `sftp`), on the port set by `sftp_port` (22 by default). The SSH server you use to administer the machine (service `ssh`) cannot share this port. Choose one of these before the installation:

 - keep `sftp_port: 22` for the users, and move the admin SSH to another port (`Port` in `/etc/ssh/sshd_config`);
 - or keep the admin SSH on port 22, and choose another `sftp_port`, for example 2222.

When moving the admin SSH, open the new port in the firewall and check that you can log in with it before closing your current session.

If the port is already in use, the installation stops. The port is shown to users in the e-mails and in the FAQ.

## Network

 - A public IPv4 address (IPv6 is optional).
 - Open inbound ports:
   - `sftp_port` (22 by default): SSH and SFTP for the users
   - the admin SSH port of the server
   - 53 TCP and UDP (DNS)
   - 80 and 443 (HTTP and HTTPS)
   - 21 and the FTP passive ports, only if your users need plain FTP

## E-mail

The server must be able to send e-mails: AutoWeb sends their access details to users, and Let's Encrypt sends certificate expiry notices.
