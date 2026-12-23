#!/usr/bin/env bash
# Build the Flutter web app and upload it to Hostinger.
#
#   scripts/deploy_web.sh dev    -> https://test.egyakin.com/app/  (API: test.egyakin.com), from branch development
#   scripts/deploy_web.sh prod   -> https://egyakin.com/app/       (API: api.egyakin.com), from branch main
#
# The app is served under /app/ of the website: the build uses --base-href /app/
# and routes use the # (hash) URL strategy, so the server only has to return
# index.html. Uploads still go to future-web-app/dev and /prod; on the server
# a symlink named `app` in the site's document root points at that folder.
# app.egyakin.com and app-dev.egyakin.com serve the same folder: the generated
# .htaccess sends them to the new address with a 301.
#
# The checked-out branch must match and equal its origin copy, with no local changes.
#
# - Uses FVM with a pinned SDK through `fvm spawn`, so the global / default
#   Flutter (and other projects on this Mac) are never switched.
# - The API host is spread over two files (ApiEndPoint.baseUrl and the
#   hand-maintained retrofit client api_services.g.dart). They are rewritten
#   to the target host only for the build and restored right after.
#   Mobile builds need nothing: ApiEndPoint.baseUrl decides the host for every
#   request (DioFactory points the client at it too), production in a release
#   build and test.egyakin.com in the others. For a release build against
#   another server pass --dart-define=API_HOST=https://test.egyakin.com
# - The web build is Wasm (skwasm) plus the JavaScript (CanvasKit) fallback.
#   main.dart.js, main.dart.mjs and main.dart.wasm are renamed with content
#   hashes: Hostinger's CDN caches .js for 7 days whatever the origin says,
#   so an unhashed name would keep old code in browsers. The .mjs loader is
#   JavaScript and is cached the same way.
set -euo pipefail

ENV_NAME="${1:-}"
FLUTTER_VERSION="${FLUTTER_VERSION:-3.47.5}"
SSH_HOST="${SSH_HOST:-hostinger}"

# Must start and end with a slash.
BASE_HREF="/app/"

case "$ENV_NAME" in
  dev)  BRANCH="development"; API_HOST="https://test.egyakin.com"; REMOTE_DIR="domains/egyakin.com/future-web-app/dev";  SITE="https://test.egyakin.com/app"; OLD_HOST="app-dev.egyakin.com" ;;
  prod) BRANCH="main"; API_HOST="https://api.egyakin.com";  REMOTE_DIR="domains/egyakin.com/future-web-app/prod"; SITE="https://egyakin.com/app";      OLD_HOST="app.egyakin.com" ;;
  *) echo "usage: $0 dev|prod" >&2; exit 1 ;;
esac

# CI deploys with a key locked by rrsync to the target folder, where paths are
# relative to that folder: the workflow sets DEPLOY_REMOTE_DIR=. for that.
REMOTE_DIR="${DEPLOY_REMOTE_DIR:-$REMOTE_DIR}"

cd "$(dirname "$0")/.."

# The `app` symlink must exist before the first /app/ build goes up: once it is
# uploaded, the old host redirects to ${SITE}/. Today's build has a
# manifest.json, so it answers there as soon as the symlink is in place.
# SKIP_APP_PATH_CHECK=1 skips this.
if [ "${SKIP_APP_PATH_CHECK:-}" != "1" ]; then
  if ! curl -fsS --max-time 30 "${SITE}/manifest.json" 2>/dev/null | grep -qi '"egyakin'; then
    echo "${SITE}/manifest.json does not serve the app yet. Create the 'app' symlink on the server first (or set SKIP_APP_PATH_CHECK=1)." >&2
    exit 1
  fi
fi

# dev builds come from development, prod from main, and only from what is on GitHub.
CURRENT_BRANCH="$(git rev-parse --abbrev-ref HEAD)"
if [ "$CURRENT_BRANCH" != "$BRANCH" ]; then
  echo "$ENV_NAME deploys from '$BRANCH', but '$CURRENT_BRANCH' is checked out. Run: git checkout $BRANCH" >&2
  exit 1
fi
if ! git diff --quiet || ! git diff --cached --quiet; then
  echo "Uncommitted changes; commit or stash them first." >&2
  exit 1
fi
git fetch -q origin "$BRANCH"
if [ "$(git rev-parse HEAD)" != "$(git rev-parse "origin/$BRANCH")" ]; then
  echo "Local $BRANCH ($(git rev-parse --short HEAD)) differs from origin/$BRANCH ($(git rev-parse --short "origin/$BRANCH")). Pull or push first." >&2
  exit 1
fi
echo "Building $ENV_NAME from $BRANCH @ $(git rev-parse --short HEAD)"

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

# Old hashed bundles in build/web would otherwise be uploaded too.
rm -rf build/web
GOOGLE_WEB_CLIENT_ID="${GOOGLE_WEB_CLIENT_ID:-520481338319-vh5rml1r61avhlq5hg8mcdru4g2bihnl.apps.googleusercontent.com}"
APPLE_SERVICE_ID="${APPLE_SERVICE_ID:-com.incodeco.EgyAkin.web}"
if [[ "$ENV_NAME" == "prod" ]]; then
  APPLE_REDIRECT_URI="${APPLE_REDIRECT_URI:-https://egyakin.com/callbacks/sign_in_with_apple}"
else
  APPLE_REDIRECT_URI="${APPLE_REDIRECT_URI:-https://test.egyakin.com/callbacks/sign_in_with_apple}"
fi

fvm spawn "$FLUTTER_VERSION" pub get
# --wasm emits skwasm (main.dart.wasm + main.dart.mjs) and the CanvasKit
# JavaScript fallback (main.dart.js). Chromium picks skwasm. Safari and
# Firefox stay on the JavaScript build (Flutter's default wasm allow-list).
fvm spawn "$FLUTTER_VERSION" build web --release --wasm \
  --base-href "$BASE_HREF" \
  --dart-define="GOOGLE_WEB_CLIENT_ID=${GOOGLE_WEB_CLIENT_ID}" \
  --dart-define="APPLE_SERVICE_ID=${APPLE_SERVICE_ID}" \
  --dart-define="APPLE_REDIRECT_URI=${APPLE_REDIRECT_URI}"

restore
trap - EXIT

cd build/web

# Cache-bust the three app entrypoints. flutter_bootstrap.js is the only file
# that names them; the .mjs loader receives the wasm bytes from that config.
for required in main.dart.js main.dart.wasm main.dart.mjs; do
  [ -f "$required" ] || { echo "Missing ${required}. The Wasm build did not emit both the skwasm module and the JavaScript fallback." >&2; exit 1; }
done
hash12() { shasum -a 256 "$1" | cut -c1-12; }
JS_HASH="$(hash12 main.dart.js)"
WASM_HASH="$(hash12 main.dart.wasm)"
MJS_HASH="$(hash12 main.dart.mjs)"
mv main.dart.js "main.dart.${JS_HASH}.js"
[ -f main.dart.js.map ] && mv main.dart.js.map "main.dart.${JS_HASH}.js.map"
mv main.dart.wasm "main.dart.${WASM_HASH}.wasm"
[ -f main.dart.wasm.map ] && mv main.dart.wasm.map "main.dart.${WASM_HASH}.wasm.map"
mv main.dart.mjs "main.dart.${MJS_HASH}.mjs"
# Hostinger does not compress .wasm. web/flutter_bootstrap.js loads this gzip
# copy and unpacks it in the browser; .pack is a name no server treats
# specially.
PACKED_WASM="main.dart.${WASM_HASH}.wasm.pack"
gzip -9 -n -c "main.dart.${WASM_HASH}.wasm" > "$PACKED_WASM"
sed -i.bak \
  -e "s#\"main.dart.js\"#\"main.dart.${JS_HASH}.js\"#g" \
  -e "s#\"main.dart.wasm\"#\"main.dart.${WASM_HASH}.wasm\"#g" \
  -e "s#\"main.dart.mjs\"#\"main.dart.${MJS_HASH}.mjs\"#g" \
  -e "s#const packedWasm = \"\";#const packedWasm = \"${PACKED_WASM}\";#" \
  flutter_bootstrap.js && rm -f flutter_bootstrap.js.bak
grep -q "main.dart.${JS_HASH}.js" flutter_bootstrap.js || { echo "flutter_bootstrap.js no longer references main.dart.js; check the loader." >&2; exit 1; }
grep -q "main.dart.${WASM_HASH}.wasm" flutter_bootstrap.js || { echo "flutter_bootstrap.js no longer references main.dart.wasm; check the loader." >&2; exit 1; }
grep -q "main.dart.${MJS_HASH}.mjs" flutter_bootstrap.js || { echo "flutter_bootstrap.js no longer references main.dart.mjs; check the loader." >&2; exit 1; }
grep -q "const packedWasm = \"${PACKED_WASM}\";" flutter_bootstrap.js || { echo "flutter_bootstrap.js no longer has the packedWasm line; check web/flutter_bootstrap.js." >&2; exit 1; }
grep -q "<base href=\"${BASE_HREF}\">" index.html || { echo "index.html has no <base href=\"${BASE_HREF}\">; check web/index.html." >&2; exit 1; }

# What the page may load and run. The part that cannot break anything (no
# other site may show the app in a frame) always applies. The full list is only
# reported in the browser's console, until CSP_ENFORCE=1 turns it on for good.
# Inline scripts of index.html are allowed by their hash.
INLINE_SCRIPTS="$(perl -MDigest::SHA=sha256_base64 -0777 -ne '
  while (m{<script>(.*?)</script>}sg) {
    my $hash = sha256_base64($1);
    $hash .= "=" while length($hash) % 4;
    print " \x27sha256-$hash\x27";
  }' index.html)"
[ -n "$INLINE_SCRIPTS" ] || { echo "No inline script found in index.html; check the CSP lines of this script." >&2; exit 1; }
CSP_FRAMES="upgrade-insecure-requests; frame-ancestors 'self'"
CSP_FULL="default-src 'self'"
CSP_FULL+="; script-src 'self'${INLINE_SCRIPTS} 'wasm-unsafe-eval' blob: https://www.gstatic.com https://accounts.google.com https://appleid.cdn-apple.com https://eu-assets.i.posthog.com"
CSP_FULL+="; worker-src 'self' blob:"
CSP_FULL+="; style-src 'self' 'unsafe-inline' https://accounts.google.com"
CSP_FULL+="; font-src 'self' data: https://fonts.gstatic.com"
# Pictures and link previews come from any site, and Flutter fetches them.
CSP_FULL+="; connect-src 'self' https: wss: data: blob:"
CSP_FULL+="; img-src 'self' https: data: blob:"
CSP_FULL+="; media-src 'self' https: data: blob:"
CSP_FULL+="; frame-src https:"
CSP_FULL+="; object-src 'none'; base-uri 'self'"
if [ "${CSP_ENFORCE:-}" = "1" ]; then
  CSP_HEADERS="Header always set Content-Security-Policy \"${CSP_FRAMES}; ${CSP_FULL}\""
else
  CSP_HEADERS="Header always set Content-Security-Policy \"${CSP_FRAMES}\"
Header always set Content-Security-Policy-Report-Only \"${CSP_FULL}\""
fi

cat > .htaccess <<HTACCESS
Options -Indexes
DirectoryIndex index.html

# Wasm module and its JS loader. A wrong Content-Type makes the browser
# refuse main.dart.wasm.
<IfModule mod_mime.c>
  AddType application/wasm .wasm
  AddType text/javascript .mjs
  AddType application/octet-stream .pack
</IfModule>

# Multi-threaded skwasm needs cross-origin isolation:
#   Header always set Cross-Origin-Opener-Policy "same-origin"
#   Header always set Cross-Origin-Embedder-Policy "credentialless"
# Those headers are not set. Google Sign-In and Sign in with Apple use
# popups, and COOP same-origin cuts the popup off from this page. Apple and
# PostHog are also loaded from other origins. Without the
# headers, Chromium still runs skwasm, in single-threaded mode.

<IfModule mod_headers.c>
# The app is behind a sign-in: keep it out of search results.
Header always set X-Robots-Tag "noindex, nofollow, noarchive"
${CSP_HEADERS}
Header always set X-Frame-Options "SAMEORIGIN"
Header always set X-Content-Type-Options "nosniff"
Header always set Referrer-Policy "strict-origin-when-cross-origin"
<FilesMatch "\.(json|bin)$">
Header set Cache-Control "no-cache"
</FilesMatch>
<FilesMatch "^(index\.html|flutter_bootstrap\.js|flutter_service_worker\.js|flutter\.js|version\.json|manifest\.json)$">
Header set Cache-Control "no-cache, no-store, must-revalidate"
</FilesMatch>
# The name changes with the content, so a browser never has to ask again.
<FilesMatch "^main\.dart\.[0-9a-f]+\.(wasm|wasm\.pack|mjs)$">
Header set Cache-Control "public, max-age=31536000, immutable"
</FilesMatch>
</IfModule>

<IfModule mod_rewrite.c>
RewriteEngine On
RewriteBase ${BASE_HREF}

# The old subdomain serves this same folder: send it to the new address.
RewriteCond %{HTTP_HOST} ^${OLD_HOST//./\\.}$ [NC]
RewriteRule ^(.*)$ ${SITE}/\$1 [R=301,L]

RewriteCond %{REQUEST_FILENAME} -f [OR]
RewriteCond %{REQUEST_FILENAME} -d
RewriteRule ^ - [L]
RewriteRule ^ index.html [L]
</IfModule>
HTACCESS

rsync -az --delete --exclude ".well-known/" --exclude ".DS_Store" -e "ssh" ./ "${SSH_HOST}:${REMOTE_DIR}/"

echo "Deployed ${ENV_NAME} (API ${API_HOST}) -> ${SITE}"

# Chrome and Edge cannot start the app if this type is wrong.
WASM_URL="${SITE}/main.dart.${WASM_HASH}.wasm"
WASM_TYPE="$(curl -s -o /dev/null --retry 3 --max-time 120 -w "%{content_type}" "$WASM_URL" || true)"
if [[ "$WASM_TYPE" != application/wasm* ]]; then
  echo "WARNING: the server sends main.dart.${WASM_HASH}.wasm as '${WASM_TYPE}', not application/wasm. The app may not open in Chrome and Edge. Fix the AddType line or go back to the previous build now." >&2
  exit 1
fi
echo "main.dart.${WASM_HASH}.wasm: ${WASM_TYPE}"

# The app still opens without the packed copy, but downloads 10 MB.
PACKED_HASH="$(curl -s --retry 3 --max-time 120 "${SITE}/${PACKED_WASM}" | gzip -dc 2>/dev/null | shasum -a 256 | cut -c1-12 || true)"
if [ "$PACKED_HASH" = "$WASM_HASH" ]; then
  echo "${PACKED_WASM}: ok, $(wc -c < "$PACKED_WASM" | tr -d ' ') bytes"
else
  echo "WARNING: ${PACKED_WASM} did not arrive as uploaded. The app works, but Chrome and Edge download the full module." >&2
fi

# For information only: a failure here does not undo or stop anything.
report() {
  local label="$1"; shift
  curl -s -o /dev/null --max-time 60 -w "${label}\n" "$@" || echo "  (no answer, curl code $?)"
}
report "index: %{http_code}" "${SITE}/"
report "main.dart.${JS_HASH}.js: %{http_code}" "${SITE}/main.dart.${JS_HASH}.js"
report "main.dart.${MJS_HASH}.mjs: %{http_code}" "${SITE}/main.dart.${MJS_HASH}.mjs"
# The old address may be gone from DNS: that is fine.
report "https://${OLD_HOST}/: %{http_code} -> %{redirect_url}" "https://${OLD_HOST}/"
