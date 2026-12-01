# Installation d'AutoWeb

Lire d'abord les [prérequis](/fr/requirements).

Toutes les commandes s'exécutent en `root`.

## 1. Paquets de base

```bash
apt install git python3-venv mariadb-server mariadb-client quota
```

## 2. Ansible

AutoWeb exécute Ansible depuis l'environnement virtuel `/opt/ansible` : ce chemin est attendu tel quel, ne pas le changer. Sous Debian 13, `pip` refuse d'installer des paquets en dehors d'un environnement virtuel (PEP 668).

Il faut Ansible 15 ou plus, pour la collection `ansible.mysql`, absente du paquet `ansible` de Debian.

```bash
python3 -m venv /opt/ansible
/opt/ansible/bin/pip install 'ansible>=15' PyMySQL
```

## 3. MariaDB

Sécuriser l'installation, puis ouvrir le client MariaDB :

```bash
mariadb-secure-installation
mariadb
```

Dans le client, créer l'utilisateur d'Ansible, en remplaçant `...` par un mot de passe robuste. Ce login et ce mot de passe seront à reporter dans la configuration (`ansible_mysql_login` et `ansible_mysql_password`, étape 6).

```sql
CREATE USER 'ansible'@'localhost' IDENTIFIED BY '...';
GRANT ALL PRIVILEGES ON *.* TO 'ansible'@'localhost' WITH GRANT OPTION;
```

## 4. Quotas

Dans `/etc/fstab`, ajouter l'option `usrquota` à la partition des fichiers des utilisateurs (`/data` par défaut), par exemple :

```
UUID=...  /data  ext4  defaults,usrquota  0  2
```

Puis activer les quotas :

```bash
mount -o remount /data
quotacheck -cum /data
quotaon -a
```

Sans quotas, passer cette étape et mettre `quotas_enabled: false` dans la configuration.

## 5. Récupération du code

```bash
git clone https://github.com/auto-web/autoweb.git /opt/autoweb
```

## 6. Configuration

```bash
cp -r /opt/autoweb/robot/data-example /opt/autoweb/robot/data
editor /opt/autoweb/robot/data/config.yml
```

Tous les paramètres sont décrits dans la [référence de configuration](/fr/configuration). Il faut au minimum renseigner le domaine, le nom d'hôte, les adresses IP, les adresses e-mail et tous les mots de passe.

Vérifier `sftp_port`, le port SSH/SFTP des utilisateurs : avec la valeur par défaut (22), le SSH d'administration du serveur doit déjà écouter sur un autre port (voir [Ports SSH](/fr/requirements#ports-ssh)).

Choisir la langue de l'interface web, de sa FAQ et des e-mails avec `interface_language` : `fr` pour le français, anglais sinon.

Le premier admin de l'interface web est créé avec `admin_login` et `admin_email`. Laisser `admin_password` vide : ce mot de passe est saisi à l'étape suivante, et n'est donc pas stocké sur le disque.

Le dossier `robot/data/` contient les mots de passe : l'installation le réserve à `root`.

## 7. Installation

```bash
cd /opt/autoweb/robot
read -rs ADMIN_PASSWORD   # mot de passe du premier admin, sans le laisser dans l'historique du shell
/opt/ansible/bin/ansible-playbook install.yml -e admin_password="$ADMIN_PASSWORD"
unset ADMIN_PASSWORD
```

L'installation met en place :

 - Apache, PHP 8.2 à 8.5 et la jail des utilisateurs ;
 - Bind9 (DNS) et le certificat Let's Encrypt wildcard ;
 - phpMyAdmin, SFTP/FTP et la limitation des e-mails sortants ;
 - l'interface web, sa base de données et le premier admin ;
 - les crons qui appliquent les actions demandées dans l'interface (toutes les minutes) et mettent à jour les quotas (toutes les 10 minutes).

Si le mot de passe admin manque, ou si `admin_login` ou `admin_email` est invalide, l'installation s'arrête avec un message qui indique quoi corriger.

## Après l'installation

 - Interface d'administration : `https://<domain_users>/admin.php`, avec `admin_login` et le mot de passe saisi.
 - phpMyAdmin : `https://pma.<domain_users>`.

Il ne reste plus qu'à créer les comptes : voir [Utilisation](/fr/usage).

## Dépannage

 - L'installation peut être relancée sans risque : corriger la configuration, puis relancer la même commande.
 - Si l'installation s'arrête parce que le port `sftp_port` est déjà utilisé, passer le SSH d'administration sur un autre port, ou choisir un autre `sftp_port` (voir [Ports SSH](/fr/requirements#ports-ssh)).
 - Si un site ne répond pas, vérifier les services : `systemctl status apache2 named mariadb`.
 - Si le certificat Let's Encrypt n'est pas obtenu, vérifier la délégation DNS (voir [prérequis](/fr/requirements)) : `dig NS <domain_users>` doit renvoyer le serveur.
