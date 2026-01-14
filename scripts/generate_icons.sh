#!/bin/bash

# SystemVibe Icon Generator - Generic Version
# This script ensures icons are placed in all possible asset locations using relative paths.

# Get the directory of the script to make paths relative
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
PROJECT_ROOT="$( dirname "$SCRIPT_DIR" )"

SOURCE_ICON="$PROJECT_ROOT/scripts/assets/app_icon.png"

# Possible Asset Locations (Relative to PROJECT_ROOT)
ASSET_PATHS=(
    "$PROJECT_ROOT/SystemVibe/Assets.xcassets/AppIcon.appiconset"
    "$PROJECT_ROOT/SystemVibe/Resources/Assets.xcassets/AppIcon.appiconset"
)

if [ ! -f "$SOURCE_ICON" ]; then
    echo "❌ Source icon not found at $SOURCE_ICON"
    exit 1
fi

echo "🎨 Generating AppIcons for all possible locations..."

for APPICONSET_DIR in "${ASSET_PATHS[@]}"; do
    if [ ! -d "$(dirname "$APPICONSET_DIR")" ]; then
        continue
    fi
    
    echo "📍 Processing: $APPICONSET_DIR"
    mkdir -p "$APPICONSET_DIR"
    rm -f "$APPICONSET_DIR"/*.png

    # Helper function for sips to ensure PNG format
    generate_png() {
        sips -z "$1" "$1" --setProperty format png "$SOURCE_ICON" --out "$APPICONSET_DIR/$2" > /dev/null 2>&1
    }

    generate_png 16 "icon_16x16.png"
    generate_png 32 "icon_16x16@2x.png"
    generate_png 32 "icon_32x32.png"
    generate_png 64 "icon_32x32@2x.png"
    generate_png 128 "icon_128x128.png"
    generate_png 256 "icon_128x128@2x.png"
    generate_png 256 "icon_256x256.png"
    generate_png 512 "icon_256x256@2x.png"
    generate_png 512 "icon_512x512.png"
    generate_png 1024 "icon_512x512@2x.png"

    # Create Contents.json
    cat <<EOF > "$APPICONSET_DIR/Contents.json"
{
  "images" : [
    { "idiom" : "mac", "size" : "16x16", "scale" : "1x", "filename" : "icon_16x16.png" },
    { "idiom" : "mac", "size" : "16x16", "scale" : "2x", "filename" : "icon_16x16@2x.png" },
    { "idiom" : "mac", "size" : "32x32", "scale" : "1x", "filename" : "icon_32x32.png" },
    { "idiom" : "mac", "size" : "32x32", "scale" : "2x", "filename" : "icon_32x32@2x.png" },
    { "idiom" : "mac", "size" : "128x128", "scale" : "1x", "filename" : "icon_128x128.png" },
    { "idiom" : "mac", "size" : "128x128", "scale" : "2x", "filename" : "icon_128x128@2x.png" },
    { "idiom" : "mac", "size" : "256x256", "scale" : "1x", "filename" : "icon_256x256.png" },
    { "idiom" : "mac", "size" : "256x256", "scale" : "2x", "filename" : "icon_256x256@2x.png" },
    { "idiom" : "mac", "size" : "512x512", "scale" : "1x", "filename" : "icon_512x512.png" },
    { "idiom" : "mac", "size" : "512x512", "scale" : "2x", "filename" : "icon_512x512@2x.png" }
  ],
  "info" : { "version" : 1, "author" : "xcode" }
}
EOF
done

# Generate .icns for DMG
echo "📦 Generating .icns file for DMG..."
ICONSET_TEMP="$PROJECT_ROOT/scripts/assets/Vibe.iconset"
mkdir -p "$ICONSET_TEMP"
# Copy from the first path that actually exists
for DIR in "${ASSET_PATHS[@]}"; do
    if [ -d "$DIR" ]; then
        cp "$DIR/"*.png "$ICONSET_TEMP/"
        break
    fi
done

iconutil -c icns "$ICONSET_TEMP" -o "$PROJECT_ROOT/scripts/assets/AppIcon.icns"
rm -rf "$ICONSET_TEMP"

echo "✅ All icons generated successfully!"
