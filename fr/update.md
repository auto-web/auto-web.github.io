# Mise à jour d'AutoWeb

Toutes les commandes s'exécutent en `root`.

## Avant la mise à jour

 - Sauvegarder `/opt/autoweb/robot/data` (la configuration), ainsi que les fichiers et les bases de données des utilisateurs.
 - PHP 8.1 et les versions antérieures ne sont plus installés. Les sites qui les utilisent encore doivent passer en PHP 8.2 ou plus, depuis l'interface, avant la mise à jour.
 - Ansible 15 ou plus est désormais nécessaire (pour la collection `ansible.mysql`). Le mettre à jour avant de rejouer l'installation :

```bash
/opt/ansible/bin/pip install -U 'ansible>=15' PyMySQL
/opt/ansible/bin/ansible-galaxy collection list ansible.mysql   # doit afficher la collection
```

 - L'interface web, sa FAQ et les e-mails sont maintenant traduits, et sont **en anglais par défaut**. Les serveurs installés avant étaient en français : pour garder le français, ajouter dans `/opt/autoweb/robot/data/config.yml`, avant de rejouer l'installation :

```yaml
interface_language: "fr"
```

## Procédure

Le playbook d'installation est idempotent : pour mettre à jour, on récupère le nouveau code et on le rejoue.

```bash
cd /opt/autoweb
git pull                                   # ou : git checkout <tag>
cd robot
/opt/ansible/bin/ansible-playbook install.yml --check --diff   # voir ce qui changerait
/opt/ansible/bin/ansible-playbook install.yml
```

Ensuite, consulter [Opérations ponctuelles](#opérations-ponctuelles) et faire celles qui ne l'ont pas encore été sur ce serveur.

Le paramètre `-e admin_password=...` n'est nécessaire que tant qu'il n'existe aucun admin.

## Base de données

Quand une mise à jour modifie la structure de la base d'AutoWeb, l'installation commence par la sauvegarder dans `/var/backups/autoweb/autoweb-<date>.sql`, puis applique les modifications. Sinon, elle ne touche pas à la base.

En cas de problème après une mise à jour, on restaure la sauvegarde :

```bash
mariadb autoweb < /var/backups/autoweb/autoweb-<date>.sql
```

Sur un serveur installé avec une ancienne version, le premier passage considère la base existante comme à jour, sans la modifier, puis applique les modifications suivantes.

## Passages partiels (tags)

Pour ne rejouer qu'une partie, on utilise `--tags`. Par exemple, après une modification de l'interface web seule :

```bash
/opt/ansible/bin/ansible-playbook install.yml --tags interface
```

| Tag | Contenu |
|---|---|
| `system` | Limites de mémoire, rotation des logs |
| `jail` | Jail des utilisateurs (Jailkit) |
| `dns` | Bind9 |
| `tls` | Certificats Let's Encrypt |
| `web` | Apache, PHP, sites web |
| `phpmyadmin` | phpMyAdmin |
| `interface` | Interface web : dépendances, configuration, base de données, premier admin, crons |
| `sftp` | SFTP et FTP |
| `mail` | Limitation des e-mails sortants |

Un tag ne gère pas les dépendances : `--tags interface` suppose par exemple que `web` a déjà été appliqué. Dans le doute, rejouer l'installation complète.

## Opérations ponctuelles

Ce sont des actions à faire une seule fois, sur les serveurs installés avant la mise à jour qui les introduit. Elles sont sans effet sur une installation neuve, et peuvent être relancées sans risque.

### Logs Apache des utilisateurs sortis de leur home

**Pourquoi.** Les logs de chaque site étaient écrits dans `~/logs`, un dossier que l'utilisateur pouvait modifier. S'il le supprimait, Apache s'arrêtait pour tous les sites au reload suivant (la rotation des logs en fait un chaque nuit).

Les logs sont maintenant écrits dans `/var/log/apache2/autoweb/<login>/`, et l'utilisateur les voit en lecture seule dans `~/logs`. Les comptes créés ou réparés après la mise à jour utilisent déjà ce nouvel emplacement. Pour les autres, tant que l'opération n'est pas faite, `~/logs` reste l'ancien dossier, et les nouveaux logs n'y apparaissent pas.

**Commande**, après la mise à jour normale :

```bash
cd /opt/autoweb/robot
/opt/ansible/bin/ansible-playbook install.yml --tags migrate-user-logs
```

Pour chaque compte, l'ancien `~/logs` est renommé en `~/logs-old` : l'utilisateur garde ainsi ses anciens logs. Puis :

 - comptes actifs : la configuration du site est régénérée, et `~/logs` affiche les nouveaux logs ;
 - comptes désactivés : `~/logs` affiche les nouveaux logs, et le site reste désactivé.

**Vérification :**

```bash
findmnt -t none -o TARGET,SOURCE,OPTIONS | grep /logs   # une ligne en lecture seule par compte
systemctl status apache2                                # active (running)
```

### Port SSH/SFTP des utilisateurs (`sftp_port`)

Le port SSH/SFTP des utilisateurs se règle maintenant avec `sftp_port` dans la configuration. Sans ce paramètre, le port 22 est conservé, comme avant : rien à faire.

Pour utiliser un autre port, ajouter `sftp_port` dans `/opt/autoweb/robot/data/config.yml` (voir [Configuration](/fr/configuration)), rejouer l'installation, puis ouvrir le port dans le pare-feu. L'installation s'arrête si le port est déjà utilisé par un autre service.

### Dossier `/opt/autoweb/data` vide

Les anciennes versions créaient un dossier `/opt/autoweb/data` inutile (la configuration est dans `/opt/autoweb/robot/data`). S'il existe et qu'il est vide, le supprimer :

```bash
rmdir /opt/autoweb/data
```
