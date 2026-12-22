#!/usr/bin/env bash
# Checks zendesk/copenhagen_theme for a release that changes anything this theme
# vendors (assets/*-bundle.js) or copies by hand (2 template blocks). Most
# releases touch modules we don't use, so this stays quiet unless it matters.
#
# Usage: .github/scripts/check-copenhagen.sh [--apply]
#   --apply  download the new bundles into assets/ and bump .copenhagen-version
#
# Env:
#   COPENHAGEN_PIN     override the pinned tag (for testing)
#   COPENHAGEN_REPORT  where to write the PR/issue body
#                      (default: $RUNNER_TEMP/copenhagen-report.md, else /tmp)
#   GITHUB_OUTPUT      set by Actions; receives pinned=, latest=, relevant=
#
# Needs: gh (authenticated), curl, git.
set -euo pipefail

UPSTREAM="zendesk/copenhagen_theme"
BUNDLES="new-request-form-bundle.js new-request-form-translations-bundle.js ticket-fields-bundle.js wysiwyg-bundle.js shared-bundle.js flash-notifications-bundle.js es-module-shims.js"
TEMPLATES="templates/new_request_page.hbs templates/document_head.hbs"
TAG_RE='^v[0-9]+\.[0-9]+\.[0-9]+$'

apply=false
if [ "${1:-}" = "--apply" ]; then apply=true; fi

cd "$(git rev-parse --show-toplevel)"
pinned="${COPENHAGEN_PIN:-$(tr -d '[:space:]' < .copenhagen-version)}"
latest="$(gh api "repos/$UPSTREAM/releases/latest" -q .tag_name)"
report="${COPENHAGEN_REPORT:-${RUNNER_TEMP:-/tmp}/copenhagen-report.md}"

# Tag names come from another org's repo and end up in branch names and shell.
for t in "$pinned" "$latest"; do
  if ! [[ "$t" =~ $TAG_RE ]]; then
    echo "Unexpected tag format: '$t'" >&2
    exit 1
  fi
done

output() { if [ -n "${GITHUB_OUTPUT:-}" ]; then echo "$1" >> "$GITHUB_OUTPUT"; fi; }
output "pinned=$pinned"
output "latest=$latest"

if [ "$pinned" = "$latest" ]; then
  echo "Up to date at $pinned."
  output "relevant=false"
  exit 0
fi

changed="$(gh api "repos/$UPSTREAM/compare/$pinned...$latest" -q '.files[].filename')"
# The compare API caps the file list at 300. Past that we can't rule anything
# out, so treat it as relevant rather than silently missing a change.
truncated=false
if [ "$(printf '%s\n' "$changed" | grep -c .)" -ge 300 ]; then truncated=true; fi

hit_bundles=""
for f in $BUNDLES; do
  if $truncated || printf '%s\n' "$changed" | grep -qxF "assets/$f"; then hit_bundles="$hit_bundles $f"; fi
done
hit_templates=""
for f in $TEMPLATES; do
  if $truncated || printf '%s\n' "$changed" | grep -qxF "$f"; then hit_templates="$hit_templates $f"; fi
done

if [ -z "$hit_bundles$hit_templates" ]; then
  echo "$pinned -> $latest: nothing this theme uses changed."
  output "relevant=false"
  exit 0
fi
output "relevant=true"
echo "$pinned -> $latest: bundles [$hit_bundles ] templates [$hit_templates ]"

checks="_Run with \`--apply\` to check the downloaded bundles._"
if $apply; then
  # All 7 move together so they always come from one tag.
  for f in $BUNDLES; do
    curl -fsSL "https://raw.githubusercontent.com/$UPSTREAM/$latest/assets/$f" -o "assets/$f"
  done
  echo "$latest" > .copenhagen-version

  # Every bare import in the bundles needs an entry in the import map, or the
  # request form fails to load. es-module-shims is the polyfill itself; skip it.
  mapped="$(grep -oE '"[a-z-]+": "\{\{asset' templates/document_head.hbs | cut -d'"' -f2 | sort -u)"
  used="$(for f in $BUNDLES; do
    if [ "$f" != "es-module-shims.js" ]; then
      grep -oE 'from ?"[a-z-]+"|import\("[a-z-]+"\)' "assets/$f" || true
    fi
  done | grep -oE '"[a-z-]+"' | tr -d '"' | sort -u)"
  missing="$(comm -13 <(printf '%s\n' "$mapped") <(printf '%s\n' "$used") | tr '\n' ' ')"
  if [ -z "${missing// /}" ]; then
    map_line="- ✅ Import map in \`templates/document_head.hbs\` covers every bare import in the bundles."
  else
    map_line="- ❌ Import map is missing: \`${missing% }\`. Add the missing entries to \`templates/document_head.hbs\` before merging."
  fi

  # document_head.hbs only loads flash notifications when this key is pending.
  if grep -q 'HC_FLASH_NOTIFICATIONS' assets/shared-bundle.js; then
    flash_line="- ✅ Storage key \`HC_FLASH_NOTIFICATIONS\` still appears in \`shared-bundle.js\`. The flash-notification gate in \`templates/document_head.hbs\` checks that key."
  else
    flash_line="- ❌ Storage key \`HC_FLASH_NOTIFICATIONS\` no longer appears in \`shared-bundle.js\`. The flash-notification gate in \`templates/document_head.hbs\` checks that key, so flash toasts after redirects would stop showing. Update the gate."
  fi
  checks="$map_line"$'\n'"$flash_line"
fi

list() { if [ -z "$1" ]; then echo "None."; else for f in $1; do echo "- \`$2$f\`"; done; fi; }
template_links() {
  if [ -z "$hit_templates" ]; then echo "None."; return; fi
  for f in $hit_templates; do
    echo "- \`$f\`: [upstream at $latest](https://github.com/$UPSTREAM/blob/$latest/$f)"
  done
}

{
  echo "## Copenhagen $pinned → $latest"
  echo
  echo "Automated weekly check: upstream changed files this theme vendors or copies."
  if $truncated; then
    echo
    echo "> The compare had 300+ files, so every tracked file is listed. Check the diff for what really changed."
  fi
  echo
  echo "- Upstream diff: https://github.com/$UPSTREAM/compare/$pinned...$latest"
  echo "- Release notes: https://github.com/$UPSTREAM/releases/tag/$latest"
  echo
  echo "### Bundles that changed"
  echo
  echo "All 7 vendored files are re-downloaded at \`$latest\` so they stay on one tag."
  echo
  list "$hit_bundles" "assets/"
  echo
  echo "### Template blocks to port by hand"
  echo
  echo "These are copied into our templates, not vendored, so this update doesn't touch them."
  echo
  template_links
  echo
  echo "### Automated checks"
  echo
  echo "$checks"
  echo
  echo "### Before merging"
  echo
  echo "- [ ] Port any template block changes above, keeping our flash-notification gate"
  echo "- [ ] Preview: Submit a request end to end (fields, attachments, description editor)"
  echo "- [ ] Preview: in-page toasts on the request form, and a flash toast after redirect"
  echo "- [ ] Update the Copenhagen version in the \`new_request_page.hbs\` and \`document_head.hbs\` comments once ported"
  echo
  echo "Closing this without merging skips these changes until the next upstream release re-raises them."
} > "$report"
echo "Report: $report"
