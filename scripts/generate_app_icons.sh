#!/usr/bin/env bash
set -e

# PROJECT 70 — AUTOMATED APP ICON GENERATOR FOR LOGO.PNG
# Usage: ./scripts/generate_app_icons.sh

LOGO_SRC="logo.png"

if [ ! -f "$LOGO_SRC" ]; then
  echo "Error: $LOGO_SRC not found in root directory!"
  exit 1
fi

echo "Converting logo.png into Android launcher icons..."

RES_DIR="android/app/src/main/res"

mkdir -p "$RES_DIR/mipmap-mdpi"
mkdir -p "$RES_DIR/mipmap-hdpi"
mkdir -p "$RES_DIR/mipmap-xhdpi"
mkdir -p "$RES_DIR/mipmap-xxhdpi"
mkdir -p "$RES_DIR/mipmap-xxxhdpi"

magick "$LOGO_SRC" -resize 48x48 "$RES_DIR/mipmap-mdpi/ic_launcher.png"
magick "$LOGO_SRC" -resize 72x72 "$RES_DIR/mipmap-hdpi/ic_launcher.png"
magick "$LOGO_SRC" -resize 96x96 "$RES_DIR/mipmap-xhdpi/ic_launcher.png"
magick "$LOGO_SRC" -resize 144x144 "$RES_DIR/mipmap-xxhdpi/ic_launcher.png"
magick "$LOGO_SRC" -resize 192x192 "$RES_DIR/mipmap-xxxhdpi/ic_launcher.png"

# Generate round launcher icons
magick "$LOGO_SRC" -resize 48x48 "$RES_DIR/mipmap-mdpi/ic_launcher_round.png"
magick "$LOGO_SRC" -resize 72x72 "$RES_DIR/mipmap-hdpi/ic_launcher_round.png"
magick "$LOGO_SRC" -resize 96x96 "$RES_DIR/mipmap-xhdpi/ic_launcher_round.png"
magick "$LOGO_SRC" -resize 144x144 "$RES_DIR/mipmap-xxhdpi/ic_launcher_round.png"
magick "$LOGO_SRC" -resize 192x192 "$RES_DIR/mipmap-xxxhdpi/ic_launcher_round.png"

echo "Running flutter pub get & flutter_launcher_icons..."
flutter pub get
dart run flutter_launcher_icons

echo "Project 70 app icons generated successfully from logo.png!"
