# Développement

## Machine de test jetable (Incus)

Le script `development/incus.sh` du dépôt crée une machine Debian 13 (trixie) avec [Incus](https://linuxcontainers.org/incus/), installée comme un vrai serveur (voir [Installation](/fr/install)) à partir des fichiers locaux du dépôt, avec la configuration `development/config.yml`.

C'est le moyen le plus rapide d'essayer AutoWeb : en une commande, on obtient une installation complète sur son propre ordinateur, sans serveur, sans nom de domaine et sans configuration DNS. L'interface web, le robot (cron), Apache, PHP 8.2 à 8.5, la jail, le DNS, phpMyAdmin, SFTP et le limiteur d'e-mails sont les vrais : les comptes créés dans l'interface sont réellement créés par le robot.

**Ce script est déconseillé en production.** Il sert uniquement à tester et à développer : certificat autosigné, quotas désactivés, mots de passe de test connus de tous (`admin` / `admin`), et fichiers copiés depuis la copie de travail locale. Pour un vrai serveur, suivre les [prérequis](/fr/requirements) et l'[installation](/fr/install).

La machine est un conteneur non privilégié : root dans la machine n'est pas root sur l'ordinateur.

Différences avec un serveur :

 - Let's Encrypt n'est pas utilisé (`--skip-tags tls`) : les sites ont un certificat autosigné pour `autoweb.localhost` et `*.autoweb.localhost` ;
 - les quotas sont désactivés (pas de partition avec `usrquota`) ;
 - SFTP écoute sur le port 2222.

### Prérequis

Installer Incus. Sous Debian 13+ et Ubuntu 24.04+ ajouter l'utilisateur au groupe incus-admin pour le lancer en mode non-root.

```bash
sudo apt install incus
sudo incus admin init --minimal
sudo usermod -aG incus-admin "$USER"   # puis se déconnecter et se reconnecter
```

Avec ufw (activé par défaut sur Ubuntu desktop), autoriser le bridge d'Incus, sinon la machine n'obtient ni adresse IPv4 ni DNS :

```bash
sudo ufw allow in on incusbr0
sudo ufw route allow in on incusbr0
sudo ufw route allow out on incusbr0
```

### Créer la machine

Depuis un clone du dépôt `autoweb` :

```bash
git clone https://github.com/auto-web/autoweb.git
cd autoweb
development/incus.sh up
```

Le script crée le conteneur `autoweb-dev`, installe les paquets de base et Ansible, copie les fichiers locaux dans `/opt/autoweb`, lance `install.yml`, puis enregistre le snapshot `installed`.

Ouvrir ensuite https://autoweb.localhost:8443/admin.php, accepter le certificat autosigné, et se connecter avec `admin` / `admin`. Les sites des comptes sont sur `https://<login>.autoweb.localhost:8443/`, et SFTP sur `sftp -P 2222 <login>@localhost`.

### Utilisation

| Commande | Effet |
|---|---|
| `development/incus.sh sync` | recopie les fichiers locaux et rejoue `install.yml`, comme une [mise à jour](/fr/update) |
| `development/incus.sh sync --tags interface` | idem, avec des options d'`ansible-playbook` (ici, l'interface web seule) |
| `development/incus.sh reset` | retour au snapshot `installed` : installation neuve, sans aucun compte |
| `development/incus.sh shell` | shell root dans la machine |
| `development/incus.sh destroy` | supprime la machine et ses snapshots |
| `development/incus.sh check` | vérifie les services (Apache, MariaDB, DNS, SFTP, cron, aucune unité en échec) et la page d'administration (authentification, ressources, fichiers internes non servis) |
| `development/incus.sh check-account` | crée un compte depuis l'interface comme le ferait un admin, attend le robot, puis vérifie l'utilisateur unix, son site PHP et ses logs en lecture seule |

`sync` ne supprime pas dans la machine les fichiers supprimés localement : utiliser `reset`, ou `destroy` puis `up`.

Logs du robot, après une action dans l'interface : `incus exec autoweb-dev -- journalctl -u cron`.

### Test de l'installation dans la CI

Le workflow GitHub Actions `install` lance `up`, `check` et `check-account` sur un runner. Comme il dure environ 15 minutes, il ne se lance qu'à la main : dans l'onglet Actions de GitHub (install > Run workflow, puis choisir la branche), ou avec `gh workflow run install.yml --ref <branche>`.

### Quotas

Pour tester les quotas, la même machine peut être une machine virtuelle avec un disque dédié : `incus launch images:debian/13 autoweb-dev --vm` (le script ne le fait pas).

## Traductions

Les textes sont écrits en anglais dans le code, et traduits avec gettext. La langue d'un serveur est `interface_language` dans sa configuration (anglais si absent).

### Textes dans le code

 - PHP : `_('Text')`, avec `sprintf()` pour les valeurs : `sprintf(_('Line %d'), $line)`.
 - Templates Twig : `{{ 'Text'|trans }}`, avec `format()` pour les valeurs : `{{ 'Hello %s %s,'|trans|format(user.first_name, user.last_name) }}`.
 - FAQ : les questions sont dans `interface/faq.ini`, une section INI par question (`section`, `question`, `answer`), dans l'ordre d'affichage. Les textes y sont en anglais, et se traduisent comme les autres.

### Mettre à jour les traductions

Les traductions sont dans `interface/locale/` : `autoweb.pot` contient tous les textes en anglais, et `<langue>/LC_MESSAGES/autoweb.po` leurs traductions. Les fichiers `.mo` compilés ne sont pas versionnés : `install.yml` les génère.

Après une modification des textes (code, templates ou `faq.ini`), régénérer les fichiers dans la machine de développement, puis les récupérer :

```bash
development/incus.sh sync --tags interface
incus exec autoweb-dev -- /opt/autoweb/development/update-translations.sh
incus file pull autoweb-dev/opt/autoweb/interface/locale/autoweb.pot interface/locale/
incus file pull autoweb-dev/opt/autoweb/interface/locale/fr/LC_MESSAGES/autoweb.po interface/locale/fr/LC_MESSAGES/
```

Dans chaque `.po`, traduire ensuite les nouveaux textes (`msgstr` vide) et vérifier ceux marqués `fuzzy` (supprimer la ligne `#, fuzzy` une fois fait). `development/incus.sh sync --tags interface` recompile les traductions pour voir le résultat.

La CI lance `development/update-translations.sh --check`, qui échoue si `autoweb.pot` n'est pas à jour, ou si un `.po` a un texte manquant, non traduit ou `fuzzy`.

### Ajouter une langue

Copier `interface/locale/autoweb.pot` vers `interface/locale/<langue>/LC_MESSAGES/autoweb.po`, remplir son en-tête (`Language`, `Plural-Forms`, `charset=UTF-8`) et le traduire. Ajouter ensuite la langue et sa locale système à `AUTOWEB_LOCALES` dans `interface/lib/I18n.php`, et à la tâche « Generate the locales of the translations » de `robot/roles/install/tasks/autoweb.yml`.
