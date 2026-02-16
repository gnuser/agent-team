#!/usr/bin/env bash
# Template engine for agent-team CLI
# Supports:
#   {{VAR}}                    — variable substitution
#   {{#IF FLAG}}...{{/IF FLAG}} — conditional blocks (including nested)

# render_template <template_file> <output_file>
# Uses TMPL_* variables for substitution and FLAG_* variables for conditionals
render_template() {
  local template="$1"
  local output="$2"

  if [ ! -f "$template" ]; then
    echo "Template not found: $template" >&2
    return 1
  fi

  mkdir -p "$(dirname "$output")"

  # Process template with python3, passing vars and flags via env
  python3 - "$template" "$output" <<'PYEOF'
import sys, re, json, os

template_path = sys.argv[1]
output_path = sys.argv[2]

# Collect template vars from environment (TMPL_ prefix)
tmpl_vars = {}
for key, val in os.environ.items():
    if key.startswith('TMPL_'):
        tmpl_vars[key[5:]] = val  # Strip TMPL_ prefix

# Collect flags from environment (FLAG_ prefix)
flags = {}
for key, val in os.environ.items():
    if key.startswith('FLAG_'):
        flags[key[5:]] = val == 'true'  # Strip FLAG_ prefix

with open(template_path) as f:
    content = f.read()

# Variable substitution
for key, val in tmpl_vars.items():
    content = content.replace("{{" + key + "}}", val)

# Process conditional blocks (innermost first, iteratively)
changed = True
while changed:
    changed = False
    def replace_block(m):
        global changed
        changed = True
        flag = m.group(1)
        body = m.group(2)
        if flags.get(flag, False):
            return body
        return ''
    content = re.sub(
        r'\{\{#IF ([A-Z_0-9]+)\}\}(.*?)\{\{/IF \1\}\}',
        replace_block,
        content,
        flags=re.DOTALL
    )

# Clean up excessive blank lines (3+ consecutive newlines → 2)
content = re.sub(r'\n{3,}', '\n\n', content)

with open(output_path, 'w') as f:
    f.write(content)
PYEOF
}

# copy_verbatim <source> <dest>
copy_verbatim() {
  local src="$1"
  local dest="$2"
  mkdir -p "$(dirname "$dest")"
  cp "$src" "$dest"
}
