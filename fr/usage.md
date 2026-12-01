# Utilisation

L'interface web est accessible sur `https://<domain_users>`, par exemple `https://autoweb.example.com`. Sa page d'accueil donne accès aux outils utilisateur, à l'administration, à phpMyAdmin, au renvoi du mot de passe et à une FAQ.

![Page d'accueil de l'interface web](/assets/images/screenshots/fr/home.png)

Les libellés en gras ci-dessous sont ceux des boutons de l'interface.

Les actions demandées dans l'interface (création d'un compte, changement de mot de passe…) sont mises en file d'attente, puis appliquées par AutoWeb dans la minute.

## Pour les admins

Se connecter sur `https://<domain_users>/admin.php` avec un compte admin.

### Liste des comptes

La page d'administration affiche l'état du serveur (CPU, RAM, charge, uptime et occupation des disques), puis le tableau des comptes (**Utilisateurs**) : nom, description, e-mail, login, mot de passe (masqué jusqu'à ce qu'on l'affiche), version PHP, quota utilisé et statut.

Au-dessus du tableau :

 - une recherche sur le nom, l'e-mail, le login ou la description (sans tenir compte des majuscules ni des accents) ;
 - un filtre par statut : **Actifs** (par défaut, avec les comptes en création), **Inactifs**, **En création** ou **Tous les statuts** ;
 - un filtre par version PHP ;
 - **Quota dépassé**, pour n'afficher que les comptes qui dépassent leur quota ;
 - **Colonnes**, pour choisir les colonnes affichées. Ce choix est gardé dans le navigateur d'une visite à l'autre.

Un clic sur l'en-tête d'une colonne trie le tableau, un second clic inverse l'ordre. La barre de quota passe au rouge à partir de 90 % du quota, et une icône d'alerte signale un quota dépassé.

![Page d'administration : état du serveur et tableau des comptes](/assets/images/screenshots/fr/admin-stats.png)

Pour chaque compte actif :

 - **Modifier** : ouvre la page du compte (voir plus bas).
 - **Réparer** : réapplique la configuration du compte (site web, jail, base de données, logs). Utile quand un site ne fonctionne plus, par exemple si l'utilisateur a abîmé ses dossiers. **Réparer tous les comptes** fait de même pour l'ensemble des comptes.
 - **Désactiver** : met le site hors ligne, en conservant ses fichiers et ses bases de données.

Les comptes désactivés sont dans le même tableau (filtre **Inactifs** ou **Tous les statuts**), avec un bouton **Réactiver**.

Un nouveau compte reste **En création** tant que le robot ne l'a pas réellement créé sur le serveur. Si la création a échoué, **Relancer la création** la relance pour ce compte, et **Relancer les créations en attente**, au-dessus du tableau, pour tous les comptes en création.

### Création des comptes

Cliquer sur **Créer un compte**, puis au choix :

 - remplir le prénom, le nom, l'e-mail et la description d'une personne ;
 - ou envoyer un fichier CSV pour créer plusieurs comptes d'un coup. Le modèle `model.csv` se télécharge sur la même page ; sa première ligne doit rester telle quelle : `first_name,last_name,email,description`.

![Création de comptes, à partir d'un fichier CSV ou manuellement](/assets/images/screenshots/fr/newuser.png)

Si une ligne est invalide (prénom ou nom manquant, e-mail invalide ou déjà utilisé), aucun compte n'est créé : les erreurs s'affichent ligne par ligne, pour corriger le fichier avant de recommencer.

AutoWeb génère le login, le sous-domaine, la base de données et les mots de passe. Une adresse e-mail ne peut servir qu'à un seul compte, et les logins réservés au serveur (`root`, `mysql`, `ansible`…, et les utilisateurs système existants) ne sont jamais attribués. Les nouveaux comptes ont le quota par défaut (`quotas_default`) et PHP 8.2.

### Page d'un compte

 - Adresse du site et espace disque utilisé.
 - Modification du quota disque (admins uniquement).
 - Choix de la version PHP du site : 8.2, 8.3, 8.4 ou 8.5.
 - Envoi des accès à l'utilisateur par e-mail.
 - Changement du mot de passe : un nouveau mot de passe est généré et envoyé par e-mail à l'utilisateur. Celui de la base de données change aussi.

![Page d'un compte, vue par un admin](/assets/images/screenshots/fr/account.png)

### Export

**Exporter** télécharge la liste des comptes actifs en CSV, sans les comptes admin ni les comptes désactivés.

## Pour les utilisateurs

Chaque compte dispose de :

 - son site web : `https://<login>.<domain_users>` ;
 - un accès SFTP (hôte `<domain_users>`, port `sftp_port`, 22 par défaut), avec son login et son mot de passe ;
 - une base de données MariaDB, également accessible avec phpMyAdmin sur `https://pma.<domain_users>`.

Les accès ne sont pas envoyés automatiquement à la création du compte : c'est un admin qui les envoie, depuis la page du compte.

En SFTP ou en SSH, l'utilisateur est enfermé dans une jail : il ne voit que son propre espace web, et peut y lancer les commandes courantes.

### Dossiers

| Dossier | Contenu |
|---|---|
| `www/` | Le site web : les fichiers déposés ici sont servis sur `https://<login>.<domain_users>`. Ce dossier ne doit être ni supprimé ni remplacé. |
| `tmp/` | Fichiers temporaires : uploads et sessions PHP. Il n'est jamais vidé automatiquement et compte dans le quota : le vider si le quota est dépassé. |
| `logs/` | `access.log` et `error.log` du site, en lecture seule : impossible de les supprimer ou de les modifier. |

### Outils utilisateur

Sur la page d'accueil, **Outils Utilisateur** (connexion avec le login et le mot de passe du compte) permet de :

 - changer la version PHP de son site ;
 - recevoir à nouveau ses accès par e-mail ;
 - changer son mot de passe (le nouveau est envoyé par e-mail).

![Outils utilisateur : la page du compte, vue par l'utilisateur](/assets/images/screenshots/fr/user-tools.png)

Un utilisateur qui a oublié son mot de passe peut aussi se le faire renvoyer depuis **Renvoi du mot de passe**, sur la page d'accueil, en saisissant son adresse e-mail.

![Renvoi du mot de passe](/assets/images/screenshots/fr/password.png)
