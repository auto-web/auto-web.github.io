# Configuration

AutoWeb se configure dans `/opt/autoweb/robot/data/config.yml`, copié depuis l'exemple commenté `/opt/autoweb/robot/data-example/config.yml` lors de l'[installation](/fr/install).

Après la modification d'un paramètre, rejouer l'installation pour l'appliquer (voir [Mise à jour](/fr/update)) :

```bash
cd /opt/autoweb/robot
/opt/ansible/bin/ansible-playbook install.yml
```

## Comptes de base de données

Choisir un mot de passe robuste et différent pour chaque compte.

| Paramètre | Description |
|---|---|
| `ansible_mysql_login` | Utilisateur MariaDB d'Ansible, créé pendant l'installation (étape 3). |
| `ansible_mysql_password` | Mot de passe de cet utilisateur. |
| `autoweb_mysql_password` | Mot de passe de l'utilisateur MariaDB de l'interface web, créé par l'installation. |
| `sendmailwrapper_mysql_password` | Mot de passe de l'utilisateur MariaDB du limiteur d'e-mails sortants, créé par l'installation. |

## Premier admin

| Paramètre | Description |
|---|---|
| `admin_login` | Login du premier admin de l'interface web : lettres minuscules et chiffres uniquement, 32 caractères maximum. |
| `admin_email` | E-mail du premier admin. C'est aussi l'adresse de contact affichée par le limiteur d'e-mails sortants. |
| `admin_password` | Laisser vide, et donner le mot de passe au lancement de l'installation : `-e admin_password='...'`. Il ne sert que tant qu'aucun admin n'existe. |

## Interface web

| Paramètre | Description |
|---|---|
| `interface_language` | Langue de l'interface web, de sa FAQ et des e-mails envoyés aux utilisateurs : `en` (anglais) ou `fr` (français). Anglais si le paramètre est absent. |
| `jobs_retention_days` | Durée de conservation des tâches terminées (réussies ou en échec), en jours. Les tâches à faire ou en cours ne sont jamais supprimées. `0` : tout garder. |

## Formulaire de renvoi du mot de passe

| Paramètre | Description |
|---|---|
| `captcha_pubkey` | Clé de site Google reCAPTCHA, affichée sur la page « Renvoi du mot de passe ». |

## Système de fichiers et quotas

| Paramètre | Description |
|---|---|
| `chroot_path` | Racine de la jail des utilisateurs, par exemple `/data/chroot`. |
| `fs` | Point de montage sur lequel les quotas sont activés, par exemple `/data`. |
| `quotas_enabled` | `true` pour appliquer les quotas disque, `false` s'ils ne sont pas configurés sur `fs`. |
| `quotas_default` | Quota disque des nouveaux comptes, en Mio (`1024` = 1 Gio), modifiable compte par compte dans l'interface. |

## Domaine, IP et serveur

| Paramètre | Description |
|---|---|
| `domain_users` | Domaine sous lequel les comptes sont créés, par exemple `autoweb.example.com` : le compte `alice` aura `alice.autoweb.example.com`. L'interface d'administration est servie sur ce domaine, et phpMyAdmin sur `pma.<domain_users>`. |
| `domain_hostname` | Nom d'hôte du serveur, par exemple `autoweb.vps.example.com`. |
| `server_ipv4` | Adresse IPv4 publique du serveur. |
| `server_ipv6` | Adresse IPv6 publique du serveur. Peut rester vide (`""`), mais le paramètre doit exister. |
| `sftp_port` | Port SSH/SFTP des utilisateurs (22 par défaut). Il ne doit pas être utilisé par le SSH d'administration du serveur : voir [Ports SSH](/fr/requirements#ports-ssh). Il est indiqué aux utilisateurs dans les e-mails et la FAQ. |

Voir [Prérequis](/fr/requirements) pour la délégation DNS correspondante.

## Let's Encrypt

| Paramètre | Description |
|---|---|
| `letsencrypt_email` | Adresse qui reçoit les avis de Let's Encrypt, par exemple l'expiration d'un certificat. |

## Limites système

| Paramètre | Description |
|---|---|
| `limits_enable` | `true` pour limiter la mémoire utilisable par les processus de chaque utilisateur. |
| `limits_peruser_memory` | Limite de mémoire par processus, en Ko (`2097152` = 2 Go). |

## Réglages avancés d'Apache et de PHP

| Paramètre | Description |
|---|---|
| `apache_advanced_enable` | `true` pour appliquer les réglages ci-dessous. |
| `apache_fcgid_max_processes` | Nombre maximal de processus PHP sur l'ensemble du serveur. |
| `apache_fcgid_peruser_min_processes` | Nombre minimal de processus PHP maintenus par site. |
| `apache_fcgid_peruser_max_processes` | Nombre maximal de processus PHP par site. |
| `apache_fcgid_connect_timeout` | Délai accordé au démarrage d'un processus PHP, en secondes. |
| `apache_fcgid_max_request_len` | Taille maximale d'une requête, en octets (`325058560` = 310 Mo). Doit rester supérieure à `post_max_size`. |
| `php_advanced_enable` | `true` pour appliquer `php_settings`. |
| `php_settings` | Réglages PHP communs à tous les sites : `memory_limit`, `post_max_size`, `upload_max_filesize`, `display_errors`, `log_errors`, `error_reporting`. |
