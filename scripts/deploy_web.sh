#!/usr/bin/env bash
# Build the Flutter web app and upload it to Hostinger.
#
#   scripts/deploy_web.sh dev    -> https://app-dev.egyakin.com  (API: test.egyakin.com)
#   scripts/deploy_web.sh prod   -> https://app.egyakin.com      (API: api.egyakin.com)
#
# - Uses FVM with a pinned SDK through `fvm spawn`, so the global / default
#   Flutter (and other projects on this Mac) are never switched.
# - The API host is spread over two files (ApiEndPoint.baseUrl and the
#   hand-maintained retrofit client api_services.g.dart). They are rewritten
#   to the target host only for the build and restored right after.
# - main.dart.js is renamed with a content hash: Hostinger's CDN caches .js
#   for 7 days whatever the origin says, so an unhashed name would keep old
#   code in browsers.
set -euo pipefail

ENV_NAME="${1:-}"
FLUTTER_VERSION="${FLUTTER_VERSION:-3.47.5}"
SSH_HOST="${SSH_HOST:-hostinger}"

case "$ENV_NAME" in
  dev)  API_HOST="https://test.egyakin.com"; REMOTE_DIR="domains/egyakin.com/future-web-app/dev";  SITE="https://app-dev.egyakin.com"; ROBOTS='Header always set X-Robots-Tag "noindex, nofollow, noarchive"' ;;
  prod)
    if [ "${ALLOW_PROD:-}" != "1" ]; then
      echo "app.egyakin.com is not wired to future-web-app/prod yet (it still serves Hostinger's placeholder)," >&2
      echo "and prod /storage has no CORS for app.egyakin.com. Wire those first, then run with ALLOW_PROD=1." >&2
      exit 1
    fi
    API_HOST="https://api.egyakin.com";  REMOTE_DIR="domains/egyakin.com/future-web-app/prod"; SITE="https://app.egyakin.com";     ROBOTS='' ;;
  *) echo "usage: $0 dev|prod" >&2; exit 1 ;;
esac

cd "$(dirname "$0")/.."

URL_FILES=(lib/app/constants/api_end_point.dart lib/app/api_services/api_services.g.dart)
if ! git diff --quiet -- "${URL_FILES[@]}"; then
  echo "Uncommitted changes in ${URL_FILES[*]}; commit or stash them first." >&2
  exit 1
fi

restore() { git checkout -- "${URL_FILES[@]}"; }
trap restore EXIT

for f in "${URL_FILES[@]}"; do
  sed -i.bak -E "s#https://(api|test)\.egyakin\.com#${API_HOST}#g" "$f" && rm -f "$f.bak"
done

fvm spawn "$FLUTTER_VERSION" pub get
fvm spawn "$FLUTTER_VERSION" build web --release --no-tree-shake-icons

restore
trap - EXIT

cd build/web

# Cache-bust main.dart.js.
HASH="$(shasum -a 256 main.dart.js | cut -c1-12)"
mv main.dart.js "main.dart.${HASH}.js"
[ -f main.dart.js.map ] && mv main.dart.js.map "main.dart.${HASH}.js.map"
sed -i.bak "s#\"main.dart.js\"#\"main.dart.${HASH}.js\"#g" flutter_bootstrap.js && rm -f flutter_bootstrap.js.bak
grep -q "main.dart.${HASH}.js" flutter_bootstrap.js || { echo "flutter_bootstrap.js no longer references main.dart.js; check the loader." >&2; exit 1; }

cat > .htaccess <<HTACCESS
Options -Indexes
DirectoryIndex index.html

<IfModule mod_headers.c>
${ROBOTS}
<FilesMatch "\.(json|bin)$">
Header set Cache-Control "no-cache"
</FilesMatch>
<FilesMatch "^(index\.html|flutter_bootstrap\.js|flutter_service_worker\.js|flutter\.js|version\.json|manifest\.json)$">
Header set Cache-Control "no-cache, no-store, must-revalidate"
</FilesMatch>
</IfModule>

<IfModule mod_rewrite.c>
RewriteEngine On
RewriteBase /
RewriteCond %{REQUEST_FILENAME} -f [OR]
RewriteCond %{REQUEST_FILENAME} -d
RewriteRule ^ - [L]
RewriteRule ^ index.html [L]
</IfModule>
HTACCESS

rsync -az --delete --exclude ".well-known/" -e "ssh" ./ "${SSH_HOST}:${REMOTE_DIR}/"

echo "Deployed ${ENV_NAME} (API ${API_HOST}) -> ${SITE}"
curl -s -o /dev/null -w "index: %{http_code}\n" "${SITE}/"
curl -s -o /dev/null -w "main.dart.${HASH}.js: %{http_code}\n" "${SITE}/main.dart.${HASH}.js"
