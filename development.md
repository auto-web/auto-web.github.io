# Development

## Disposable test machine (Incus)

The `development/incus.sh` script of the repository creates a Debian 13 (trixie) machine with [Incus](https://linuxcontainers.org/incus/), installed like a real server (see [Install](/install)) from the local files of the repository, with the configuration `development/config.yml`.

It is the quickest way to try AutoWeb: with one command, you get a complete installation on your own computer, with no server, no domain name and no DNS setup. The web interface, the robot (cron), Apache, PHP 8.2 to 8.5, the jail, DNS, phpMyAdmin, SFTP and the outgoing mail limiter are the real ones: accounts created in the interface are really created by the robot.

**This script is not recommended for production.** It is meant for testing and development only: self-signed certificate, quotas disabled, well-known test passwords (`admin` / `admin`), and files copied from your local working copy. For a real server, follow the [requirements](/requirements) and the [installation](/install).

The machine is an unprivileged container: root in the machine is not root on your computer.

Differences with a server:

 - Let's Encrypt is skipped (`--skip-tags tls`): the sites use a self-signed certificate for `autoweb.localhost` and `*.autoweb.localhost`;
 - quotas are disabled (no partition with `usrquota`);
 - SFTP listens on port 2222.

### Requirements

Install Incus. On Debian 13+ and Ubuntu 24.04+, add your user to the `incus-admin` group to run it without root.

```bash
sudo apt install incus
sudo incus admin init --minimal
sudo usermod -aG incus-admin "$USER"   # then log out and in again
```

With ufw (enabled by default on Ubuntu desktops), allow the Incus bridge, otherwise the machine gets no IPv4 address and no DNS:

```bash
sudo ufw allow in on incusbr0
sudo ufw route allow in on incusbr0
sudo ufw route allow out on incusbr0
```

### Create the machine

From a clone of the `autoweb` repository:

```bash
git clone https://github.com/auto-web/autoweb.git
cd autoweb
development/incus.sh up
```

The script creates the container `autoweb-dev`, installs the base packages and Ansible, copies the local files to `/opt/autoweb`, runs `install.yml`, then saves the snapshot `installed`.

Then open https://autoweb.localhost:8443/admin.php, accept the self-signed certificate, and log in with `admin` / `admin`. The sites of the accounts are at `https://<login>.autoweb.localhost:8443/`, and SFTP at `sftp -P 2222 <login>@localhost`.

### Use

| Command | Effect |
|---|---|
| `development/incus.sh sync` | copies the local files again and replays `install.yml`, like an [update](/update) |
| `development/incus.sh sync --tags interface` | same, with `ansible-playbook` options (here, the web interface only) |
| `development/incus.sh reset` | back to the snapshot `installed`: fresh installation, no accounts |
| `development/incus.sh shell` | root shell in the machine |
| `development/incus.sh destroy` | deletes the machine and its snapshots |
| `development/incus.sh check` | checks the services (Apache, MariaDB, DNS, SFTP, cron, no failed unit) and the admin page (authentication, assets, internal files not served) |
| `development/incus.sh check-account` | creates an account from the interface as an admin does, waits for the robot, then checks the unix user, its PHP site and its read-only logs |

`sync` does not delete in the machine the files deleted locally: use `reset`, or `destroy` then `up`.

Robot logs, after an action in the interface: `incus exec autoweb-dev -- journalctl -u cron`.

### Installation test in the CI

The GitHub Actions workflow `install` runs `up`, `check` and `check-account` on a runner. It takes about 15 minutes, so it only runs when started by hand: in the Actions tab of GitHub (install > Run workflow, then choose the branch), or with `gh workflow run install.yml --ref <branch>`.

### Quotas

To test the quotas, the same machine can be a virtual machine with a dedicated disk: `incus launch images:debian/13 autoweb-dev --vm` (not done by the script).

## Translations

The texts are written in English in the code, and translated with gettext. The language of a server is `interface_language` in its configuration (English when missing).

### Texts in the code

 - PHP: `_('Text')`, with `sprintf()` for the values: `sprintf(_('Line %d'), $line)`.
 - Twig templates: `{{ 'Text'|trans }}`, with `format()` for the values: `{{ 'Hello %s %s,'|trans|format(user.first_name, user.last_name) }}`.
 - FAQ: the questions are in `interface/faq.ini`, one INI section per question (`section`, `question`, `answer`), in display order. Their texts are in English, and are translated like the others.

### Updating the translations

The translations are in `interface/locale/`: `autoweb.pot` holds all the texts in English, and `<language>/LC_MESSAGES/autoweb.po` their translations. The compiled `.mo` files are not versioned: `install.yml` generates them.

After a change of the texts (code, templates or `faq.ini`), generate the files again in the development machine, then get them back:

```bash
development/incus.sh sync --tags interface
incus exec autoweb-dev -- /opt/autoweb/development/update-translations.sh
incus file pull autoweb-dev/opt/autoweb/interface/locale/autoweb.pot interface/locale/
incus file pull autoweb-dev/opt/autoweb/interface/locale/fr/LC_MESSAGES/autoweb.po interface/locale/fr/LC_MESSAGES/
```

Then, in each `.po`, translate the new texts (empty `msgstr`) and check the ones marked `fuzzy` (remove the `#, fuzzy` line once done). `development/incus.sh sync --tags interface` compiles the translations again to see the result.

The CI runs `development/update-translations.sh --check`, which fails when `autoweb.pot` is not up to date, or when a `.po` has a missing, untranslated or `fuzzy` text.

### Adding a language

Copy `interface/locale/autoweb.pot` to `interface/locale/<language>/LC_MESSAGES/autoweb.po`, fill in its header (`Language`, `Plural-Forms`, `charset=UTF-8`) and translate it. Then add the language and its system locale to `AUTOWEB_LOCALES` in `interface/lib/I18n.php`, and to the task "Generate the locales of the translations" of `robot/roles/install/tasks/autoweb.yml`.
