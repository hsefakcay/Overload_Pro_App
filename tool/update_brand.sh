#!/usr/bin/env bash
# Regenerates app icons and the native launch screen from design/brand/.
#
# Usage: tool/update_brand.sh
#
# Runs the generators and then re-applies two fixes they would undo:
#  - flutter_launcher_icons sets ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_
#    SYMBOL_EXTENSIONS to "AppIcon" in the Xcode project (must stay YES).
#  - flutter_native_splash resets the iOS LaunchScreen background to white,
#    which flashes before the graphite launch image is drawn.
set -euo pipefail

cd "$(dirname "$0")/.."

swift tool/brand_assets.swift
dart run flutter_launcher_icons
dart run flutter_native_splash:create

sed -i '' \
  's/ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS = AppIcon;/ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS = YES;/' \
  ios/Runner.xcodeproj/project.pbxproj

# Graphite (#0E0F11) as sRGB components.
sed -i '' \
  's#<color key="backgroundColor" red="1" green="1" blue="1" alpha="1" colorSpace="custom" customColorSpace="sRGB"/>#<color key="backgroundColor" red="0.0549" green="0.0588" blue="0.0667" alpha="1" colorSpace="custom" customColorSpace="sRGB"/>#' \
  ios/Runner/Base.lproj/LaunchScreen.storyboard

echo "Brand assets updated."
