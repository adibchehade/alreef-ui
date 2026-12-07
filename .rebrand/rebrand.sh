#!/usr/bin/env bash
# Rebrand a 3x-ui checkout as "Alreef" (repo: adibchehade/alreef-ui).
# Visible branding only: the x-ui command, service and folders stay the same.
# Usage: rebrand.sh /path/to/3x-ui-checkout
set -euo pipefail
cd "${1:?path to 3x-ui checkout}"

OWNER=adibchehade
REPO=alreef-ui
BRAND=Alreef

# Text files only, outside .git and lockfiles
mapfile -t FILES < <(grep -rIl --exclude-dir=.git --exclude-dir=node_modules \
  --exclude=package-lock.json --exclude=pnpm-lock.yaml --exclude=go.sum \
  -e '3[xX]-[uU][iI]' -e '[Mm][Hh][Ss]anaei' -e 'sanaei\.dev' -e 'hsanaeii' . || true)

perl -pi -e '
  # protect third-party projects and upstream dependencies
  s#yukh975/3X-UI-Manager#\x01A#g;
  s#nike38rus/3x-ui-exporter#\x01B#g;
  s#terraform-provider-3x-ui#\x01C#g;
  s#([Mm][Hh][Ss]anaei)/(mtg-multi|sponsors)#\x01D$2#g;
  s#MHSanaei/3x-ui\##\x01E#g;
  s#docs\.sanaei\.dev#\x01F#g;

  # repo / module / image paths
  s#[Mm][Hh][Ss]anaei([/%]2?F?)3[xX]-[uU][iI]#'"$OWNER"'$1'"$REPO"'#g;
  s#hsanaeii/3x-ui#'"$OWNER"'/'"$REPO"'#g;
  s#donate\.sanaei\.dev/?#alreef.es/#g;
  s#buymeacoffee\.com/MHSanaei#alreef.es#g;

  # display names and slugs
  s#3X-UI#'"$BRAND"'#g;
  s#3x-ui#'"$REPO"'#g;

  # restore protected
  s#\x01A#yukh975/3X-UI-Manager#g;
  s#\x01B#nike38rus/3x-ui-exporter#g;
  s#\x01C#terraform-provider-3x-ui#g;
  s#\x01D#mhsanaei/#g;
  s#\x01E#MHSanaei/3x-ui\##g;
  s#\x01F#docs.sanaei.dev#g;
' "${FILES[@]}"

# Rename icon / media files that carry the old name, and their references
for f in $(find . -path ./.git -prune -o -name '3x-ui-*' -print); do
  git mv -f "$f" "${f//3x-ui-/$REPO-}" 2>/dev/null || mv "$f" "${f//3x-ui-/$REPO-}"
done

# Credit the original project (required by GPL-3.0 notices)
cat > NOTICE.md <<EOF
# Notice

$BRAND is a rebranded build of [3x-ui](https://github.com/MHSanaei/3x-ui)
by MHSanaei and contributors, licensed under the GNU GPL v3.0 (see LICENSE).
Modifications: branding, repository and release URLs.
EOF

echo "Rebrand done. Remaining old references:"
grep -rIn --exclude-dir=.git --exclude-dir=node_modules --exclude=package-lock.json --exclude=go.sum \
  -e '3X-UI' -e '[Mm][Hh][Ss]anaei' . | grep -v 'NOTICE.md\|mtg-multi\|/sponsors\|3X-UI-Manager\|3x-ui#' | head -20 || true

# Leftovers: Windows exe metadata and upstream funding links
sed -i 's/"CompanyName": "MHSanaei"/"CompanyName": "Alreef"/' winres/winres.json
rm -f .github/FUNDING.yml
sed -i 's/│  ${green}Alreef Panel Management Script${plain}                │/│  ${green}Alreef Panel Management Script${plain}               │/' x-ui.sh
grep -rlI 'alreef-ui/master/' --exclude-dir=.git . | xargs -r sed -i 's#alreef-ui/master/#alreef-ui/main/#g'
grep -rlI --include=*.tsx --include=*.ts "'3X'" frontend/src | xargs -r sed -i "s/'3X'/'AR'/g"
python3 -I "$(dirname "$0")/make_icons.py" .
cp frontend/public/icons/alreef-ui-512.png winres/icon.png
sed -i 's/"3x-ui-frontend"/"alreef-ui-frontend"/' frontend/package-lock.json
