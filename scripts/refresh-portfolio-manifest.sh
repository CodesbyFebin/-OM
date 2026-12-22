#!/usr/bin/env bash
set -euo pipefail
manifest="${1:-portfolio-manifest.json}"
tmp=$(mktemp "${manifest}.XXXXXX")
trap 'rm -f "$tmp"' EXIT
jq -e '
  if type != "object" or (.quality_metrics | type) != "object"
  then error("invalid portfolio manifest")
  else now as $now
    | .updated_at = ($now | strftime("%Y-%m-%dT%H:%M:%SZ"))
    | .quality_metrics.last_audit = ($now | strftime("%Y-%m-%d"))
  end
' "$manifest" > "$tmp"
chmod --reference="$manifest" "$tmp"
mv -- "$tmp" "$manifest"
