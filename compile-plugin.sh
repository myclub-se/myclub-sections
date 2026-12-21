#!/bin/bash

cd "$(dirname "$0")" || exit 1

# Switch to the Node.js version in .nvmrc (installed by nvm if missing)
export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"
if [ -s "$NVM_DIR/nvm.sh" ]; then
  . "$NVM_DIR/nvm.sh"
  nvm install || exit 1
else
  echo "nvm not found, using $(node -v). Required Node.js version: see .nvmrc" >&2
fi

# Remove previous compiled information
rm languages/*.json
rm myclub-sections.zip
rm -fR blocks/build

# Install all node.js dependencies
npm install

# Build Gutenberg blocks
npm run build

# Extract and rename translations
wp i18n make-json languages --no-purge
python3 tools/update_translation_files.py

# Create a zip file for the plugin. Everything goes under a top-level
# myclub-sections/ folder: without one, WordPress (7.1.4 and later) installs the
# plugin in a folder with a random suffix, so an upload never replaces the
# installed copy and the two copies clash.
plugin_dir="$(pwd)"
staging_dir="$(mktemp -d)"
trap 'rm -rf "$staging_dir"' EXIT
ln -s "$plugin_dir" "$staging_dir/myclub-sections"
(
  cd "$staging_dir" || exit 1
  zip -r "$plugin_dir/myclub-sections.zip" myclub-sections \
    -x "myclub-sections/tools/*" -x "myclub-sections/.idea/*" -x "*.git*" \
    -x "myclub-sections/node_modules/*" -x "myclub-sections/compile-plugin.sh" \
    -x "myclub-sections/.nvmrc" -x "myclub-sections/.npmrc" \
    -x "myclub-sections/myclub-sections.scss" -x "myclub-sections/.distignore" \
    -x "myclub-sections/assets/*" -x "myclub-sections/myclub-sections.zip"
) || exit 1
