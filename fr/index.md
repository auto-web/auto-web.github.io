## Auto-Web

AutoWeb est une interface d'hébergement web simple, pour Debian.

Elle permet à n'importe qui d'héberger soi-même plusieurs sites web, chacun sur un sous-domaine d'un même domaine, et de les administrer facilement.

Elle est d'abord pensée pour l'hébergement « entre amis » : une personne fait tourner le serveur et y héberge les sites de son entourage. Un enseignant en développement web peut aussi y créer en quelques clics un espace web pour chacun de ses élèves.

AutoWeb est écrit en PHP (l'interface web) et en Ansible (les playbooks), et fournit des environnements web PHP + MariaDB.

![Administration des comptes dans AutoWeb](/assets/images/screenshots/admin.png)

## Fonctionnalités

 - Installation et configuration automatiques d'Apache, PHP (FastCGI), MariaDB, Bind9, phpMyAdmin, SFTP et FTP
 - Un sous-domaine par compte (`<login>.<votre domaine>`), avec un certificat Let's Encrypt wildcard commun à tous
 - PHP 8.2, 8.3, 8.4 et 8.5 installés en parallèle : chaque site choisit sa version
 - Création des comptes un par un, ou en masse depuis un fichier CSV ; export CSV des comptes actifs
 - Shell chrooté (Jailkit) et accès SFTP : chaque utilisateur ne voit que son propre espace web, et ne peut rien lancer en dehors
 - Quotas disque, limites de mémoire et de processus par utilisateur, limitation des e-mails sortants
 - Chaque utilisateur consulte les logs d'accès et d'erreurs de son site, sans pouvoir les supprimer ni les modifier
 - Plusieurs admins (des enseignants, par exemple) peuvent consulter les bases de données de tous les utilisateurs
 - État du serveur en un coup d'œil : CPU, RAM, charge, disques

## Limites

 - Les mots de passe des utilisateurs sont stockés en clair dans la base d'AutoWeb, pour pouvoir les renvoyer à ceux qui les ont oubliés.
 - Les admins peuvent lire les bases de données des utilisateurs, mais pas leurs fichiers ni leurs logs.
 - L'interface web et les e-mails envoyés aux utilisateurs n'existent qu'en français (à moins de modifier les fichiers).
 - AutoWeb a besoin d'un serveur dédié ou d'un conteneur virtuel à lui seul : il prend la main sur la configuration d'Apache, de Bind9 et de MariaDB.
