#!/usr/bin/env bash
# Build step for DigitalOcean App Platform (static site).
# Injects proxy links from build-time env vars so secrets never live in this public repo.
#
#   TG_PROXY_URL     tg://proxy?server=...&port=...&secret=ee...   (FakeTLS)
#   TG_WEBPROXY_URL  tg://webproxy?server=...&secret=dd...         (WEB)
#
# Fails the build if a variable is missing or a placeholder survives, so a
# misconfigured deploy never goes live (App Platform keeps the previous one).
set -euo pipefail

: "${TG_PROXY_URL:?TG_PROXY_URL is not set}"
: "${TG_WEBPROXY_URL:?TG_WEBPROXY_URL is not set}"

case "$TG_PROXY_URL" in tg://proxy\?*) ;; *) echo "TG_PROXY_URL must start with tg://proxy?" >&2; exit 1 ;; esac
case "$TG_WEBPROXY_URL" in tg://webproxy\?*) ;; *) echo "TG_WEBPROXY_URL must start with tg://webproxy?" >&2; exit 1 ;; esac
for v in "$TG_PROXY_URL" "$TG_WEBPROXY_URL"; do
  case "$v" in *[\"\<\>\'\ ]*) echo "proxy URL contains characters unsafe for HTML/JS" >&2; exit 1 ;; esac
done

# Output goes to dist/ (App Platform "Output directory"); sources stay untouched.
OUT=dist
rm -rf "$OUT"
for f in index.html tls/index.html web/index.html; do
  mkdir -p "$OUT/$(dirname "$f")"
  content=$(<"$f")
  # Quoted replacements: '&' in the URLs must stay literal (bash 5.2 patsub_replacement).
  content=${content//__TG_PROXY_URL__/"$TG_PROXY_URL"}
  content=${content//__TG_WEBPROXY_URL__/"$TG_WEBPROXY_URL"}
  printf '%s\n' "$content" > "$OUT/$f"
done

if grep -rl '__TG_[A-Z]*_URL__' "$OUT"; then
  echo "unreplaced placeholder left in the files above" >&2
  exit 1
fi
echo "proxy links injected"
