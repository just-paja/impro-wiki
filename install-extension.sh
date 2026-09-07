#!/usr/bin/env bash
set -euo pipefail

url="$1"
name="$2"
full_path="/var/www/html/extensions/$name"

rm -rf "$full_path"
mkdir -p "$full_path"
curl -fSL "$url" | tar --strip-components=1 -x -z -C "$full_path"

if [ -f "$full_path/composer.json" ]; then
  cd "$full_path"
  php -r '$p="composer.json"; $j=json_decode(file_get_contents($p), true, 512, JSON_THROW_ON_ERROR); unset($j["require-dev"], $j["scripts"]); file_put_contents($p, json_encode($j, JSON_PRETTY_PRINT|JSON_UNESCAPED_SLASHES).PHP_EOL);'
  COMPOSER_ALLOW_SUPERUSER=1 composer install --no-dev --no-interaction --optimize-autoloader
fi
