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

# Copy app icon
if [ -f "assets/lid-sleep.icns" ]; then
    cp "assets/lid-sleep.icns" "$APP_BUNDLE/Contents/Resources/"
    echo -e "${GREEN}✅ App icon copied${NC}"
else
    echo -e "${YELLOW}⚠️  App icon not found at assets/lid-sleep.icns${NC}"
fi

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

# Code sign the app
echo -e "${BLUE}✍️  Signing the application...${NC}"
codesign --force --deep --sign - "$APP_BUNDLE"
echo -e "${GREEN}✅ App signed successfully${NC}"

# Verify the signing
codesign --verify --verbose "$APP_BUNDLE" && echo -e "${GREEN}✅ Signature verified${NC}"

echo -e "${GREEN}✅ App bundle created: $APP_BUNDLE${NC}"
echo -e "${BLUE}📱 You can now run the app:${NC}"
echo -e "   open $APP_BUNDLE"

# Check if create-dmg is installed
if ! command -v create-dmg &> /dev/null; then
    echo -e "${YELLOW}⚠️  create-dmg not found. Installing via Homebrew...${NC}"
    if ! command -v brew &> /dev/null; then
        echo -e "${YELLOW}⚠️  Homebrew not found. Please install it from https://brew.sh${NC}"
        echo "Then run: brew install create-dmg"
        exit 1
    fi
    brew install create-dmg
fi

# Create DMG
echo -e "${BLUE}📦 Creating DMG installer...${NC}"

DMG_NAME="$APP_NAME-$VERSION"
DMG_PATH="$BUILD_DIR/$DMG_NAME.dmg"

# Remove old DMG if exists
rm -f "$DMG_PATH"

# Build create-dmg command with optional parameters
CREATE_DMG_OPTS=(
    --volname "$APP_NAME"
    --volicon "assets/lid-sleep.icns"
    --window-pos 200 120
    --window-size 640 380
    --icon-size 100
    --icon "$APP_NAME.app" 160 185
    --hide-extension "$APP_NAME.app"
    --app-drop-link 480 185
)

# Add background if it exists
if [ -f "assets/dmg-background.png" ]; then
    CREATE_DMG_OPTS+=(--background "assets/dmg-background.png")
    echo -e "${GREEN}✅ Using DMG background${NC}"
fi

# Create the DMG
create-dmg "${CREATE_DMG_OPTS[@]}" "$DMG_PATH" "$APP_BUNDLE" || true

# create-dmg returns non-zero even on success sometimes, so check if file exists
if [ -f "$DMG_PATH" ]; then
    echo -e "${GREEN}✅ DMG created: $DMG_PATH${NC}"
    echo -e "${GREEN}🎉 Build complete!${NC}"
else
    echo -e "${YELLOW}⚠️  DMG creation may have issues. Check the output above.${NC}"
fi
