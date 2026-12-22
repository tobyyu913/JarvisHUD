#!/bin/zsh
set -eu
cd "$(dirname "$0")/.."
dest=build/JarvisHUD.app/Contents/Resources/Browser
cache="$PWD/build/runtime"
mkdir -p "$cache"
archive=node-v24.24.0-darwin-arm64
digest=a729e07b7a04780eaf657544ab0a6d6c25a64a06f835cbc4caf50d9fe4126e14
if ! echo "$digest  $cache/node.tar.gz" | shasum -a 256 -c - >/dev/null 2>&1; then
  curl --retry 3 -fsSL "https://nodejs.org/dist/v24.24.0/$archive.tar.gz" -o "$cache/node.tar.gz"
fi
echo "$digest  $cache/node.tar.gz" | shasum -a 256 -c -
tar -xzf "$cache/node.tar.gz" -C "$cache" "$archive/bin/node" "$archive/LICENSE"
(cd Browser && npm ci --ignore-scripts --no-audit --no-fund)
node="$cache/$archive/bin/node"
rev=$("$node" -p "require('./Browser/node_modules/playwright-core/browsers.json').browsers.find(x=>x.name==='chromium-headless-shell').revision")
export PLAYWRIGHT_BROWSERS_PATH="$HOME/Library/Caches/ms-playwright"
shellDir="$PLAYWRIGHT_BROWSERS_PATH/chromium_headless_shell-$rev/chrome-headless-shell-mac-arm64"
if [[ ! -x "$shellDir/chrome-headless-shell" ]]; then
  "$node" Browser/node_modules/playwright-core/cli.js install chromium --only-shell
fi
test -x "$shellDir/chrome-headless-shell"
rm -rf "$dest"
mkdir -p "$dest/node_modules"
cp Browser/search.cjs "$dest/"
cp -R Browser/node_modules/{playwright-core,ipaddr.js} "$dest/node_modules/"
cp "$node" "$dest/node"
cp "$cache/$archive/LICENSE" "$dest/LICENSE.node"
cp -R "$shellDir" "$dest/Chromium"
for binary in "$dest"/Chromium/*.dylib "$dest/Chromium/chrome-headless-shell" "$dest/node"; do
  codesign --force --sign "$1" "$binary"
done
