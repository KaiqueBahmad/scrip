#!/bin/sh
set -e

# Regenerates the frontend's runtime config from an env var set at `docker run`/compose
# time, so a pulled image can point at a different API host/port with no rebuild — see
# frontend/src/lib/api.ts. Escape backslashes and quotes so the value can't break out of
# the string literal.
escaped=$(printf '%s' "${API_BASE_URL:-}" | sed 's/\\/\\\\/g; s/"/\\"/g')

cat > /usr/share/nginx/html/env-config.js <<EOF
window.__SCRIP_CONFIG__ = {
  apiBaseUrl: "${escaped}"
};
EOF

# BASE_PATH: the path the panel is served under, when a proxy puts it behind a prefix (e.g. /scrip/).
# Normalized to start and end with "/"; the proxy strips the prefix before reaching this nginx.
base_path="/${BASE_PATH:-}/"
base_path=$(printf '%s' "$base_path" | sed 's#//*#/#g')
case "$base_path" in
  *[!A-Za-z0-9/._~-]*) echo "BASE_PATH has characters other than letters, digits and / . _ ~ -: $BASE_PATH" >&2; exit 1 ;;
esac
sed -i "s#<base href=\"[^\"]*\"#<base href=\"$base_path\"#" /usr/share/nginx/html/index.html

exec "$@"
