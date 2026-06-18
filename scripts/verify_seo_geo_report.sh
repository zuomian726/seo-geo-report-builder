#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 ]]; then
  cat >&2 <<'USAGE'
Usage:
  verify_seo_geo_report.sh <ssh-host> [site-root] [public-domain] [http-host] [report-path]

Example:
  verify_seo_geo_report.sh my-server /var/www/example https://example.com example.com /admin/geo-report
USAGE
  exit 2
fi

host="$1"
site_root="${2:-/var/www/site}"
public_domain="${3:-https://example.com}"
http_host="${4:-example.com}"
report_path="${5:-/admin/geo-report}"

ssh "$host" bash -s -- "$site_root" "$public_domain" "$http_host" "$report_path" <<'REMOTE'
set -euo pipefail

site_root="$1"
public_domain="$2"
http_host="$3"
report_path="$4"

cd "$site_root"

printf '__PROJECT__\n'
pwd

printf '__PYTHON__\n'
command -v python3 || true

printf '__SCHEDULE__\n'
crontab -l 2>/dev/null | grep -En 'seo|geo|search|gsc|collector|maintenance' || true

printf '__STATUS_SNAPSHOT__\n'
for f in storage/seo_status.json storage/seo-status.json storage/logs/seo-status.json; do
  if [[ -f "$f" ]]; then
    echo "$f"
    STATUS_FILE="$f" python3 - <<'PY' 2>/dev/null || head -40 "$f"
import json
import os
from pathlib import Path

p = Path(os.environ["STATUS_FILE"])
j = json.loads(p.read_text())
print("generated_at=" + str(j.get("generated_at") or j.get("finished_at") or j.get("started_at") or ""))
print("errors=" + str(len(j.get("errors", []))))
print("checks=" + str(len(j.get("checks", []))))
PY
  fi
done

printf '__HTTP_LOCAL_VHOST__\n'
for u in \
  "$report_path?lang=zh" \
  "$report_path?lang=en" \
  "/sitemap.xml" \
  "/sitemap-hubs.xml" \
  "/sitemap-images.xml" \
  "/sitemap-news.xml" \
  "/llms.txt" \
  "/storage/seo_status.json" \
  "/storage/logs/seo-status.json" \
  "/src/" \
  "/scripts/"; do
  printf '%s ' "$u"
  curl -s -H "Host: $http_host" -o /dev/null -w '%{http_code}\n' --max-time 15 "http://127.0.0.1$u"
done

printf '__HTTP_PUBLIC_SMOKE__\n'
for u in \
  "$report_path?lang=zh" \
  "/sitemap.xml" \
  "/llms.txt"; do
  printf '%s ' "$u"
  curl -s -o /dev/null -w '%{http_code}\n' --max-time 15 "$public_domain$u"
done
REMOTE
