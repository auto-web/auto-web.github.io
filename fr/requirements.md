# Prérequis

## Debian 13 (trixie)

AutoWeb repose étroitement sur la configuration des paquets Debian.

Partir d'un serveur **Debian 13 (trixie)** fraîchement installé : c'est la version sur laquelle AutoWeb est installé et testé. D'autres versions de Debian peuvent fonctionner, mais ne sont pas testées.

Toutes les commandes de cette documentation s'exécutent en `root`.

## Partitions et disques

Idéalement, prévoir les partitions suivantes :

 - `/` : le système de fichiers racine.
 - `/data` : partition ou disque des fichiers des utilisateurs, sur lequel les quotas seront activés. Un autre point de montage convient aussi, à condition de l'indiquer dans la configuration (`fs`).
 - `/var` : partition ou disque des données variables : bases MariaDB, logs Apache des sites (`/var/log/apache2/autoweb/`) et sauvegardes de la base d'AutoWeb (`/var/backups/autoweb/`).

## Nom de domaine et DNS

AutoWeb crée un sous-domaine par compte sous un même domaine, par exemple `alice.autoweb.example.com` sous `autoweb.example.com`.

Le serveur fait office de serveur DNS pour ce domaine : AutoWeb installe Bind9 et ajoute un enregistrement à chaque nouveau compte. Ce DNS lui sert aussi à obtenir un certificat Let's Encrypt wildcard (`*.autoweb.example.com`).

Chez le fournisseur DNS, dans la zone parente (`example.com`), déléguer le domaine au serveur :

```
autoweb.example.com.          NS    autoweb.vps.example.com.
autoweb.vps.example.com.      A     <IPv4 du serveur>
autoweb.vps.example.com.      AAAA  <IPv6 du serveur, s'il y en a une>
```

`autoweb.example.com` correspond au paramètre `domain_users`, et `autoweb.vps.example.com` au paramètre `domain_hostname` (voir [Configuration](/fr/configuration)).

## Ports SSH

Les utilisateurs se connectent en SSH et en SFTP à un serveur SSH dédié et chrooté (service `sftp`), sur le port défini par `sftp_port` (22 par défaut). Le SSH d'administration du serveur (service `ssh`) ne peut pas partager ce port. Avant l'installation, choisir l'une des deux solutions :

 - garder `sftp_port: 22` pour les utilisateurs, et passer le SSH d'administration sur un autre port (`Port` dans `/etc/ssh/sshd_config`) ;
 - ou garder le SSH d'administration sur le port 22, et choisir un autre `sftp_port`, par exemple 2222.

En changeant le port du SSH d'administration, penser à l'ouvrir dans le pare-feu, et vérifier qu'on arrive à se connecter dessus avant de fermer la session en cours.

Si le port est déjà occupé, l'installation s'arrête. Le port est indiqué aux utilisateurs dans les e-mails et dans la FAQ.

## Réseau

 - Une adresse IPv4 publique (l'IPv6 est facultative).
 - Ports entrants ouverts :
   - `sftp_port` (22 par défaut) : SSH et SFTP des utilisateurs
   - le port du SSH d'administration du serveur
   - 53 TCP et UDP (DNS)
   - 80 et 443 (HTTP et HTTPS)
   - 21 et les ports passifs FTP, seulement si les utilisateurs ont besoin du FTP

## E-mail

Le serveur doit pouvoir envoyer des e-mails : AutoWeb envoie leurs accès aux utilisateurs, et Let's Encrypt prévient de l'expiration des certificats.
