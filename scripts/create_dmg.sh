#!/bin/bash

# SystemVibe Professional DMG Creation Script - Generic Version
# This script builds the app, generates icons, and creates a professional DMG using relative paths.

# Get project root from script location
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
PROJECT_ROOT="$( dirname "$SCRIPT_DIR" )"
cd "$PROJECT_ROOT"

APP_NAME="SystemVibe"
DMG_NAME="SystemVibe.dmg"
VOLUME_NAME="SystemVibeInstaller"
STAGING_DIR="dmg_staging"
ICON_ICNS="scripts/assets/AppIcon.icns"

echo "🚀 Starting professional DMG creation for $APP_NAME..."

# 1. Clean up
echo "🧹 Cleaning previous builds..."
rm -rf DerivedData "$STAGING_DIR" "$DMG_NAME" SystemVibe_temp.dmg 2>/dev/null || true
hdiutil detach "/Volumes/$VOLUME_NAME" 2>/dev/null || true
sleep 1

# 2. Generate Icons
echo "🎨 Running icon generation..."
chmod +x scripts/generate_icons.sh
./scripts/generate_icons.sh

# 3. Build Release
echo "🏗 Building Release version (with clean)..."
xcodebuild -project SystemVibe.xcodeproj \
           -scheme SystemVibe \
           -configuration Release \
           -derivedDataPath ./DerivedData \
           clean build > /dev/null

if [ $? -ne 0 ]; then
    echo "❌ Build failed!"
    exit 1
fi

APP_PATH="./DerivedData/Build/Products/Release/$APP_NAME.app"

# 4. Create writable disk image
echo "📦 Creating writable disk image..."
hdiutil create -size 300m -fs HFS+ -volname "$VOLUME_NAME" -ov SystemVibe_temp.dmg > /dev/null
MOUNT_RESULT=$(hdiutil attach SystemVibe_temp.dmg)
MOUNT_POINT=$(echo "$MOUNT_RESULT" | grep "/Volumes/" | sed 's/.*\/Volumes\///' | awk '{print "/Volumes/" $0}')

if [ -z "$MOUNT_POINT" ]; then
    echo "❌ Error: Could not mount the temporary DMG."
    exit 1
fi

echo "📍 Mounted at: $MOUNT_POINT"
sleep 2

# 5. Copy files
echo "📂 Arranging files in DMG..."
cp -R "$APP_PATH" "$MOUNT_POINT/"
ln -s /Applications "$MOUNT_POINT/Applications"

# 6. Set DMG Volume Icon
if [ -f "$ICON_ICNS" ]; then
    echo "🖼 Setting DMG volume icon..."
    cp "$ICON_ICNS" "$MOUNT_POINT/.VolumeIcon.icns"
    /usr/bin/SetFile -a C "$MOUNT_POINT"
    /usr/bin/SetFile -a V "$MOUNT_POINT/.VolumeIcon.icns"
fi

# 7. Use AppleScript for layout
echo "🎨 Setting up installer view layout..."
APPLESCRIPT="
    tell application \"Finder\"
        set diskName to \"$VOLUME_NAME\"
        tell disk diskName
            open
            set current view of container window to icon view
            set toolbar visible of container window to false
            set statusbar visible of container window to false
            set the bounds of container window to {400, 100, 1000, 500}
            set theViewOptions to the icon view options of container window
            set icon size of theViewOptions to 120
            set arrangement of theViewOptions to not arranged
            
            set position of item \"$APP_NAME.app\" to {160, 200}
            set position of item \"Applications\" to {440, 200}
            
            update without registering applications
            delay 2
            close
        end tell
    end tell
"
echo "$APPLESCRIPT" | osascript
sleep 2

# 8. Detach and Convert
echo "🧹 Finalizing DMG..."
sync
sleep 1
hdiutil detach "$MOUNT_POINT"
sleep 2
hdiutil convert SystemVibe_temp.dmg -format UDZO -o "$DMG_NAME" > /dev/null

rm SystemVibe_temp.dmg
rm -rf "$STAGING_DIR"

# 9. Force Finder refresh
killall Finder 2>/dev/null || true

echo "🎉 Done! $DMG_NAME is ready in the project root."
