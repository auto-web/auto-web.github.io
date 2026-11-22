#!/bin/sh
# Takes the screenshots of the documentation (assets/images/screenshots/) from the Incus
# development machine of AutoWeb (see development.md: "development/incus.sh up" in the
# autoweb repository), with a headless Chromium running inside the machine.
#
# The machine must contain a few user accounts (created from the interface or with a CSV
# import), at least one of them active and not admin: its pages are used for the account
# and user tools screenshots.
#
# Usage: _scripts/screenshots.sh
#   MACHINE=autoweb-dev  Incus machine
#   ADMIN=admin:admin    login:password of an admin of the interface
#   ACCOUNT=<login>      account shown on the account pages (default: first active non-admin)
#
# Needs python3 with PIL (Pillow) on the host, to trim the empty bottom of the pages.

set -eu

MACHINE=${MACHINE:-autoweb-dev}
ADMIN=${ADMIN:-admin:admin}
SITE=https://autoweb.localhost
OUT=$(cd "$(dirname "$0")/.." && pwd)/assets/images/screenshots
TMP=$(mktemp -d)
TEMPLATE=/opt/autoweb/interface/templates/admin/index.twig

mkdir -p "$OUT"

run() {
    incus exec "$MACHINE" -- sh -c "$1"
}

# The admin template is changed in the machine for some screenshots: always put it back
restore() {
    run "[ -f $TEMPLATE.orig ] && mv $TEMPLATE.orig $TEMPLATE; rm -f /opt/autoweb/interface/shot-setup.html" || true
    rm -rf "$TMP"
}
trap restore EXIT INT TERM

# Chromium and the name of the site, in the machine only
run 'grep -q " autoweb.localhost$" /etc/hosts || echo "127.0.0.1 autoweb.localhost" >> /etc/hosts
dpkg -s chromium chromium-l10n >/dev/null 2>&1 || DEBIAN_FRONTEND=noninteractive apt-get install -y -q --no-install-recommends chromium chromium-l10n fonts-dejavu-core >/dev/null'

if [ -z "${ACCOUNT:-}" ]; then
    ACCOUNT=$(run 'mariadb -N autoweb -e "SELECT unix_username FROM autoweb_users WHERE is_active = 1 AND is_admin = 0 ORDER BY unix_username LIMIT 1"')
fi
[ -n "$ACCOUNT" ] || { echo "No active user account in $MACHINE: create some accounts first." >&2; exit 1; }
ACCOUNT_ID=$(run "mariadb -N autoweb -e \"SELECT id FROM autoweb_users WHERE unix_username = '$ACCOUNT'\"")
ACCOUNT_PASSWORD=$(run "mariadb -N autoweb -e \"SELECT unix_password FROM autoweb_users WHERE unix_username = '$ACCOUNT'\"")

# Fresh browser profile; the password column of the accounts table is hidden (kept in localStorage)
run 'rm -rf /root/shotprof
echo "<script>localStorage.setItem(\"autoweb.users.hiddenColumns\", JSON.stringify([\"password\"]));</script>" > /opt/autoweb/interface/shot-setup.html'
run "chromium --headless --no-sandbox --ignore-certificate-errors --disable-gpu --user-data-dir=/root/shotprof --virtual-time-budget=2000 --dump-dom $SITE/shot-setup.html >/dev/null 2>&1; rm /opt/autoweb/interface/shot-setup.html"

# shot <name> <width> <url>: page screenshot, white margins trimmed.
# French browser, as the interface (labels of the file inputs, for example).
shot() {
    run "LANGUAGE=fr chromium --lang=fr-FR --headless --no-sandbox --ignore-certificate-errors --disable-gpu --user-data-dir=/root/shotprof --hide-scrollbars --window-size=$2,2000 --virtual-time-budget=3000 --screenshot=/root/shot.png '$3' >/dev/null 2>&1"
    incus file pull "$MACHINE/root/shot.png" "$TMP/$1.png"
    python3 -I - "$TMP/$1.png" "$OUT/$1.png" <<'EOF'
import sys
from PIL import Image, ImageChops
im = Image.open(sys.argv[1]).convert('RGB')
# Non-white content, plus a margin
box = ImageChops.difference(im, Image.new('RGB', im.size, 'white')).getbbox() or (0, 0, im.width, im.height)
m = 30
im = im.crop((max(0, box[0] - m), max(0, box[1] - m), min(im.width, box[2] + m), min(im.height, box[3] + m)))
im.save(sys.argv[2], optimize=True)
EOF
    echo "$OUT/$1.png"
}

AS_ADMIN="https://$ADMIN@autoweb.localhost"
AS_USER="https://$ACCOUNT:$ACCOUNT_PASSWORD@autoweb.localhost"

shot home 1600 "$SITE/"
shot password 1600 "$SITE/password.php"
shot newuser 1600 "$AS_ADMIN/newuser.php"
shot account 1600 "$AS_ADMIN/user.php?user_id=$ACCOUNT_ID"
shot user-tools 1600 "$AS_USER/user.php"

# Accounts table with all the statuses ("Tous les statuts" selected), as in the README
run "cp $TEMPLATE $TEMPLATE.orig
sed -i 's|<option value=\"active\" selected>|<option value=\"active\">|; s|<option value=\"\">Tous les statuts|<option value=\"\" selected>Tous les statuts|' $TEMPLATE"
shot admin 1920 "$AS_ADMIN/admin.php"

# Server status opened
run "cp $TEMPLATE.orig $TEMPLATE
sed -i 's|accordion-button collapsed|accordion-button|; s|accordion-collapse collapse\"|accordion-collapse collapse show\"|' $TEMPLATE"
shot admin-stats 1920 "$AS_ADMIN/admin.php"
