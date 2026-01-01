#!/bin/bash
set -e

# Configuration
APP_NAME="LidSleep"
VERSION="2.0.0"
BUILD_DIR="build"
SOURCE_DIR="src"

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${BLUE}🔨 Building native $APP_NAME.app...${NC}"

# Clean previous builds
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"

# Check if Xcode command line tools are installed
if ! command -v swiftc &> /dev/null; then
    echo -e "${YELLOW}⚠️  Swift compiler not found. Installing Xcode Command Line Tools...${NC}"
    xcode-select --install
    echo "Please run this script again after installation completes."
    exit 1
fi

echo -e "${BLUE}📦 Compiling Swift app...${NC}"

# Create app bundle structure
APP_BUNDLE="$BUILD_DIR/$APP_NAME.app"
mkdir -p "$APP_BUNDLE/Contents/MacOS"
mkdir -p "$APP_BUNDLE/Contents/Resources"

# Copy Info.plist
cp "$SOURCE_DIR/Info.plist" "$APP_BUNDLE/Contents/Info.plist"

# Compile Swift code for both architectures (Universal Binary)
echo -e "${BLUE}🏗️  Building universal binary...${NC}"

# Build for arm64
swiftc "$SOURCE_DIR/LidSleepApp.swift" \
    -o "$BUILD_DIR/LidSleep_arm64" \
    -target arm64-apple-macos12.0 \
    -framework Cocoa \
    -framework ServiceManagement \
    -O

# Build for x86_64
swiftc "$SOURCE_DIR/LidSleepApp.swift" \
    -o "$BUILD_DIR/LidSleep_x86_64" \
    -target x86_64-apple-macos12.0 \
    -framework Cocoa \
    -framework ServiceManagement \
    -O

# Create universal binary
lipo -create \
    "$BUILD_DIR/LidSleep_arm64" \
    "$BUILD_DIR/LidSleep_x86_64" \
    -output "$APP_BUNDLE/Contents/MacOS/$APP_NAME"

# Clean up temporary binaries
rm "$BUILD_DIR/LidSleep_arm64" "$BUILD_DIR/LidSleep_x86_64"

echo -e "${GREEN}✅ Compilation successful!${NC}"

# Verify the binary architecture
echo -e "${BLUE}📊 Binary architectures:${NC}"
file "$APP_BUNDLE/Contents/MacOS/$APP_NAME"
lipo -info "$APP_BUNDLE/Contents/MacOS/$APP_NAME"

# Create PkgInfo
echo -n "APPL????" > "$APP_BUNDLE/Contents/PkgInfo"

echo -e "${GREEN}✅ App bundle created: $APP_BUNDLE${NC}"
echo -e "${BLUE}📱 You can now run the app:${NC}"
echo -e "   open $APP_BUNDLE"

# Create DMG
echo -e "${BLUE}📦 Creating DMG installer...${NC}"

DMG_NAME="$APP_NAME-$VERSION"
DMG_PATH="$BUILD_DIR/$DMG_NAME.dmg"

# Remove old DMG if exists
rm -f "$DMG_PATH"

# Create temporary directory for DMG contents
TMP_DMG_DIR="$BUILD_DIR/dmg_contents"
rm -rf "$TMP_DMG_DIR"
mkdir -p "$TMP_DMG_DIR"

# Copy app to temporary directory
cp -R "$APP_BUNDLE" "$TMP_DMG_DIR/"

# Create Applications symlink
ln -s /Applications "$TMP_DMG_DIR/Applications"

# Create the DMG
hdiutil create -volname "$APP_NAME" \
    -srcfolder "$TMP_DMG_DIR" \
    -ov \
    -format UDZO \
    "$DMG_PATH"

# Clean up
rm -rf "$TMP_DMG_DIR"

echo -e "${GREEN}✅ DMG created: $DMG_PATH${NC}"
echo -e "${GREEN}🎉 Build complete!${NC}"
