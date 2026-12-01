#!/bin/sh
# Takes the screenshots of the documentation, in English (assets/images/screenshots/en/) and in
# French (assets/images/screenshots/fr/), from the Incus development machine of AutoWeb (see
# development.md: "development/incus.sh up" in the autoweb repository), with a headless Chromium
# running inside the machine.
#
# The machine must contain a few user accounts (created from the interface or with a CSV
# import), at least one of them active and not admin: its pages are used for the account
# and user tools screenshots.
#
# Usage: _scripts/screenshots.sh
#   MACHINE=autoweb-dev  Incus machine
#   ADMIN=admin:admin    login:password of an admin of the interface
#   ACCOUNT=<login>      account shown on the account pages (default: first active non-admin)
#   PENDING=<login>      account shown as "being created" in the accounts table (default: last
#                        active non-admin)
#   HIDDEN=<SQL>         accounts left out of the screenshots (default: the test accounts of
#                        development/incus.sh check-account and of the CI)
#
# The accounts tables are saved before the screenshots, and restored after them: the hidden and
# pending accounts are only changed during the screenshots. The cron of the robot is stopped
# meanwhile, so that it does not act on these changes.
#
# Needs python3 with PIL (Pillow) on the host, to trim the white margins of the pages.

set -eu

MACHINE=${MACHINE:-autoweb-dev}
ADMIN=${ADMIN:-admin:admin}
HIDDEN=${HIDDEN:-"description LIKE 'Account of incus.sh%' OR unix_username REGEXP '[0-9]'"}
BACKUP=/root/shot-accounts.sql
SITE=https://autoweb.localhost
OUT=$(cd "$(dirname "$0")/.." && pwd)/assets/images/screenshots
TMP=$(mktemp -d)
INTERFACE=/opt/autoweb/interface
TEMPLATE=$INTERFACE/templates/admin/index.twig
CONFIG=$INTERFACE/config.php

run() {
    incus exec "$MACHINE" -- sh -c "$1"
}

# The admin template, the language of the interface and the accounts are changed in the machine
# for the screenshots: always put them back, then start the cron of the robot again
restore() {
    run "[ -f $TEMPLATE.orig ] && mv $TEMPLATE.orig $TEMPLATE; [ -f $CONFIG.orig ] && mv $CONFIG.orig $CONFIG; rm -f $INTERFACE/shot-setup.html
[ -s $BACKUP ] && mariadb autoweb < $BACKUP && rm $BACKUP
systemctl start cron" || true
    rm -rf "$TMP"
}
trap restore EXIT INT TERM

# Chromium (with its translations) and the name of the site, in the machine only
run 'grep -q " autoweb.localhost$" /etc/hosts || echo "127.0.0.1 autoweb.localhost" >> /etc/hosts
dpkg -s chromium chromium-l10n >/dev/null 2>&1 || DEBIAN_FRONTEND=noninteractive apt-get install -y -q --no-install-recommends chromium chromium-l10n fonts-dejavu-core >/dev/null'

# Accounts of the screenshots: test accounts left out, one account being created
run "systemctl stop cron
mariadb-dump autoweb autoweb_users autoweb_quotas > $BACKUP.tmp && mv $BACKUP.tmp $BACKUP"
run "mariadb autoweb -e \"DELETE FROM autoweb_users WHERE is_admin = 0 AND ($HIDDEN)\""
if [ -z "${ACCOUNT:-}" ]; then
    ACCOUNT=$(run 'mariadb -N autoweb -e "SELECT unix_username FROM autoweb_users WHERE status = \"active\" AND is_admin = 0 ORDER BY unix_username LIMIT 1"')
fi
if [ -z "${PENDING:-}" ]; then
    PENDING=$(run 'mariadb -N autoweb -e "SELECT unix_username FROM autoweb_users WHERE status = \"active\" AND is_admin = 0 ORDER BY unix_username DESC LIMIT 1"')
fi
run "mariadb autoweb -e \"UPDATE autoweb_users SET status = 'pending' WHERE unix_username = '$PENDING' AND unix_username <> '$ACCOUNT'\""
[ -n "$ACCOUNT" ] || { echo "No active user account in $MACHINE: create some accounts first." >&2; exit 1; }
ACCOUNT_ID=$(run "mariadb -N autoweb -e \"SELECT id FROM autoweb_users WHERE unix_username = '$ACCOUNT'\"")
ACCOUNT_PASSWORD=$(run "mariadb -N autoweb -e \"SELECT unix_password FROM autoweb_users WHERE unix_username = '$ACCOUNT'\"")

# Fresh browser profile; the password column of the accounts table is hidden (kept in localStorage)
run "rm -rf /root/shotprof
echo '<script>localStorage.setItem(\"autoweb.users.hiddenColumns\", JSON.stringify([\"password\"]));</script>' > $INTERFACE/shot-setup.html"
run "chromium --headless --no-sandbox --ignore-certificate-errors --disable-gpu --user-data-dir=/root/shotprof --virtual-time-budget=2000 --dump-dom $SITE/shot-setup.html >/dev/null 2>&1; rm $INTERFACE/shot-setup.html"

run "cp $TEMPLATE $TEMPLATE.orig; cp $CONFIG $CONFIG.orig"

# shot <language> <name> <width> <url>: page screenshot, white margins trimmed.
# Browser in the same language as the interface (labels of the file inputs, for example).
shot() {
    run "LANGUAGE=$1 chromium --lang=$1 --headless --no-sandbox --ignore-certificate-errors --disable-gpu --user-data-dir=/root/shotprof --hide-scrollbars --window-size=$3,2000 --virtual-time-budget=3000 --screenshot=/root/shot.png '$4' >/dev/null 2>&1"
    incus file pull "$MACHINE/root/shot.png" "$TMP/shot.png"
    python3 -I - "$TMP/shot.png" "$OUT/$1/$2.png" <<'EOF'
import sys
from PIL import Image, ImageChops
im = Image.open(sys.argv[1]).convert('RGB')
# Non-white content, plus a margin
box = ImageChops.difference(im, Image.new('RGB', im.size, 'white')).getbbox() or (0, 0, im.width, im.height)
m = 30
im = im.crop((max(0, box[0] - m), max(0, box[1] - m), min(im.width, box[2] + m), min(im.height, box[3] + m)))
im.save(sys.argv[2], optimize=True)
EOF
    echo "$OUT/$1/$2.png"
}

AS_ADMIN="https://$ADMIN@autoweb.localhost"
AS_USER="https://$ACCOUNT:$ACCOUNT_PASSWORD@autoweb.localhost"

for lang in en fr; do
    mkdir -p "$OUT/$lang"
    run "sed -i \"s|^\\\$interface_language=.*|\\\$interface_language='$lang';|\" $CONFIG; grep -q \"^\\\$interface_language='$lang';\" $CONFIG"

    run "cp $TEMPLATE.orig $TEMPLATE"
    shot $lang home 1600 "$SITE/"
    shot $lang password 1600 "$SITE/password.php"
    shot $lang newuser 1600 "$AS_ADMIN/newuser.php"
    shot $lang account 1600 "$AS_ADMIN/user.php?user_id=$ACCOUNT_ID"
    shot $lang user-tools 1600 "$AS_USER/user.php"

    # Accounts table with all the statuses selected, as in the README of autoweb
    run "sed -i 's|<option value=\"active\" selected>|<option value=\"active\">|; s|<option value=\"\">|<option value=\"\" selected>|' $TEMPLATE"
    shot $lang admin 1920 "$AS_ADMIN/admin.php"

    # Server status opened, default filter
    run "cp $TEMPLATE.orig $TEMPLATE
sed -i 's|accordion-button collapsed|accordion-button|; s|accordion-collapse collapse\"|accordion-collapse collapse show\"|' $TEMPLATE"
    shot $lang admin-stats 1920 "$AS_ADMIN/admin.php"
done
