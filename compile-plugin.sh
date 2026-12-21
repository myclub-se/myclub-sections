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

# Create a zip file for the plugin
zip -r myclub-sections.zip . -x "tools/*" -x ".idea/*" -x "*.git*" -x "node_modules/*" -x "compile-plugin.sh" -x ".nvmrc" -x ".npmrc" -x "myclub-sections.scss" -x ".distignore" -x ".gitignore" -x "assets/*"
