#!/bin/bash

# Abort script on any error
set -e

# Terminal colors for beautiful outputs
GREEN='\033[0;32m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Extract app name from this script's directory
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
PROJECT_NAME=$(basename "$SCRIPT_DIR")
APP_NAME="${1:-MyApp}"
OUTPUT_NAME="${APP_NAME}.ipa"

echo -e "${CYAN}====================================================${NC}"
echo -e "${CYAN}   ${APP_NAME} - iOS IPA Generator Script   ${NC}"
echo -e "${CYAN}====================================================${NC}"

# Navigate to the project root directory where project.yml resides
cd "$SCRIPT_DIR"

echo -e "${YELLOW}[1/5] Running XcodeGen to regenerate the project...${NC}"
if command -v xcodegen &> /dev/null; then
    xcodegen generate
    echo -e "${GREEN}✓ Xcode project successfully updated by XcodeGen.${NC}"
else
    echo -e "${RED}✗ Error: xcodegen is not installed or not in PATH.${NC}"
    echo -e "${YELLOW}Please install it via 'brew install xcodegen' and retry.${NC}"
    exit 1
fi

echo -e "\n${YELLOW}[2/5] Cleaning previous builds...${NC}"
xcodebuild clean \
    -project "${APP_NAME}.xcodeproj" \
    -scheme "${APP_NAME}" \
    -configuration Release \
    CODE_SIGNING_ALLOWED=NO \
    CODE_SIGNING_REQUIRED=NO

echo -e "\n${YELLOW}[3/5] Archiving ${APP_NAME} application (Signing Bypassed)...${NC}"
# Archive the project into xcarchive format
xcodebuild archive \
    -project "${APP_NAME}.xcodeproj" \
    -scheme "${APP_NAME}" \
    -configuration Release \
    -archivePath "build/${APP_NAME}.xcarchive" \
    CODE_SIGNING_ALLOWED=NO \
    CODE_SIGNING_REQUIRED=NO \
    CODE_SIGN_IDENTITY="" \
    CODE_SIGN_ENTITLEMENTS="" \
    AD_HOC_CODE_SIGNING_ALLOWED=YES

echo -e "${GREEN}✓ App successfully archived.${NC}"

echo -e "\n${YELLOW}[4/5] Preparing Payload container for IPA packaging...${NC}"
# Remove any existing payload or build files
rm -rf "build/Payload" "build/${OUTPUT_NAME}"

# Create Payload folder structure
mkdir -p "build/Payload"

# Copy compiled .app directory into the Payload folder
cp -R "build/${APP_NAME}.xcarchive/Products/Applications/${APP_NAME}.app" "build/Payload/"

echo -e "${GREEN}✓ App directory copied to Payload.${NC}"

echo -e "\n${YELLOW}[5/5] Compressing Payload into ${OUTPUT_NAME}...${NC}"
# Zip it up as .ipa format (from inside the build folder to avoid path nesting)
cd build
zip -r "${OUTPUT_NAME}" Payload/ > /dev/null

echo -e "${GREEN}✓ IPA file created successfully.${NC}"

echo -e "\n${CYAN}====================================================${NC}"
echo -e "${GREEN}🎉 BUILD COMPLETE!${NC}"
echo -e "Your unsigned IPA is ready for side-loading or simulator installation."
echo -e "File Location: ${GREEN}${SCRIPT_DIR}/build/${OUTPUT_NAME}${NC}"
echo -e "You can deploy this on your iPhone using tools like Sideloadly, AltStore, or TrollStore."
echo -e "${CYAN}====================================================${NC}"
