#!/usr/bin/env bash
set -eo pipefail

CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/emoji-picker"
OUT="${CACHE_DIR}/emoji.list"
mkdir -p "$CACHE_DIR"

# Future (optional):
# - Unicode official names: /usr/share/unicode/emoji/emoji-test.txt
# - CLDR keywords: /usr/share/unicode/cldr/common/annotations/en.xml

node > "$OUT" <<'NODE'
function loadGemoji() {
  // gemoji export shapes differ depending on Node/module format:
  // - array
  // - { gemoji: [...] }
  // - { default: [...] }
  const mod = require("gemoji");
  if (Array.isArray(mod)) return mod;
  if (mod && Array.isArray(mod.gemoji)) return mod.gemoji;
  if (mod && Array.isArray(mod.default)) return mod.default;
  throw new Error("Unexpected gemoji export shape");
}

function uniq(list) {
  return Array.from(new Set(list.filter(Boolean)));
}

let entries;
try {
  entries = loadGemoji();
} catch (e) {
  console.error("Missing gemoji or unsupported export shape.");
  console.error("Install with: npm install gemoji");
  console.error("Details:", e.message);
  process.exit(1);
}

for (const e of entries) {
  if (!e.emoji) continue;

  const names = Array.isArray(e.names) ? e.names : [];
  const tags  = Array.isArray(e.tags)  ? e.tags  : [];

  // gemoji uses names[0] as the primary GitHub shortcode, e.g. "rofl"
  const primary = names[0];
  if (!primary) continue;

  // Search tokens (in addition to the displayed :primary:)
  // - remaining aliases
  // - tags
  const tokens = uniq(names.slice(1).concat(tags));

  // Output format:
  // <emoji> :<primary>: <tokens...>
  // Keep it simple and stable for QML/rofi parsing.
  process.stdout.write(
    `${e.emoji} :${primary}:${tokens.length ? " " + tokens.join(" ") : ""}\n`
  );
}
NODE

echo "Wrote: $OUT"
echo "Lines: $(wc -l < "$OUT")"
