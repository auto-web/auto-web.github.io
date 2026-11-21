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

## Network

 - A public IPv4 address (IPv6 is optional).
 - Open inbound ports:
   - 22 (SSH and SFTP)
   - 53 TCP and UDP (DNS)
   - 80 and 443 (HTTP and HTTPS)
   - 21 and the FTP passive ports, only if your users need plain FTP

## E-mail

The server must be able to send e-mails: AutoWeb sends their access details to users, and Let's Encrypt sends certificate expiry notices.
