#!/usr/bin/env bash
# Deep rebrand, run after rebrand.sh: renames the x-ui command, service, folders,
# release archives, env vars (XUI_* -> ALREEF_*), docs site, sponsors and support links.
# Usage: rebrand_full.sh /path/to/checkout
set -euo pipefail
cd "${1:?path to checkout}"
HERE="$(cd "$(dirname "$0")" && pwd)"

mapfile -t FILES < <(grep -rIl --exclude-dir=.git --exclude-dir=node_modules --exclude-dir=.rebrand \
  --exclude=package-lock.json --exclude=pnpm-lock.yaml --exclude=go.sum \
  -e '[xX]-[uU][iI]' -e 'XUI_' -e '3x-ipl' -e '3xui' -e 'sanaei' -e 'XrayUI' -e 'xui_support' . || true)

perl -pi -e '
  # names, paths, service, command (not when part of a longer word like 3x-ui)
  s/(?<![0-9A-Za-z])x-ui(?![A-Za-z0-9])/alreef/g;
  s/(?<![0-9A-Za-z])X-UI(?![A-Za-z0-9])/Alreef/g;
  s/(?<![0-9A-Za-z])x-ui-/alreef-/g;
  # environment variables
  s/\bXUI_/ALREEF_/g;
  # fail2ban jail, docker names
  s/3x-ipl/alreef-ipl/g;
  s/\b3xui(_|\b)/alreef$1/g;
  # docs site + support channels
  s#docs\.sanaei\.dev#docs.alreef.es#g;
  s#t\.me/xui_support#t.me/alreef_support#g;
  s#telegramChannel = .XrayUI.#telegramChannel = \x27alreef_support\x27#g;
  s#raw\.githubusercontent\.com/mhsanaei/sponsors/refs/heads/main/3X/#raw.githubusercontent.com/adibchehade/alreef-ui/main/sponsors/#g;
' "${FILES[@]}"

# docs repo owner
sed -i "s/user: 'MHSanaei'/user: 'adibchehade'/g" docs/lib/shared.ts

# panel docs button -> own docs site
sed -i "s#const DOCS_URL = .*#const DOCS_URL = 'https://docs.alreef.es/';#" frontend/src/layouts/AppSidebar.tsx

# rename files carrying x-ui
for f in $(find . -path ./.git -prune -o -path ./node_modules -prune -o -name 'x-ui*' -print); do
  n="$(dirname "$f")/$(basename "$f" | sed 's/^x-ui/alreef/')"
  git mv -f "$f" "$n" 2>/dev/null || mv "$f" "$n"
done
echo alreef > internal/config/name

# empty sponsors list (add your own entries later)
mkdir -p sponsors/logos
[ -f sponsors/sponsors.json ] || printf '{\n  "contact": "https://alreef.es/",\n  "sponsors": []\n}\n' > sponsors/sponsors.json
touch sponsors/logos/.gitkeep

# logos, favicon, screenshots
python3 -I "$HERE/make_icons.py" .
python3 -I "$HERE/fix_screens.py" .
echo "Full rebrand done."
echo docs.alreef.es > docs/public/CNAME
