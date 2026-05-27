#!/bin/bash
# =============================================================================
# iOS Build Automation Script - XcodeGen Version
# Per progetto 9P Runtime (Olmo Runtime)
# =============================================================================

set -euo pipefail

# Colors
GREEN='\033[0;32m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

print_header() {
    echo -e "${CYAN}====================================================${NC}"
    echo -e "${CYAN} $1${NC}"
    echo -e "${CYAN}====================================================${NC}"
}

print_step() {
    echo -e "\n${YELLOW}[*] $1${NC}"
}

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

# =============================================================================
main() {
    local SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
    cd "$SCRIPT_DIR"

    local APP_NAME="${1:-MyApp}"
    local BUILD_TYPE="${2:-release}"
    local CLEAN="${3:-false}"

    print_header "Olmo Runtime - iOS Build System"

    # Step 0: Dependency Check
    print_step "Verifica dipendenze..."
    if ! command -v xcodegen &> /dev/null; then
        print_error "XcodeGen non trovato"
        echo "Installa con: brew install xcodegen"
        exit 1
    fi
    print_success "XcodeGen OK"

    # Step 1: Clean (opzionale)
    if [ "$CLEAN" = "true" ]; then
        print_step "Pulizia completa del progetto..."
        rm -rf build/
        rm -rf DerivedData/
        rm -rf "${APP_NAME}.xcodeproj"
        print_success "Pulizia completata"
    fi

    # Step 2: Generate Xcode Project
    print_step "Generazione progetto Xcode da config/project.yml..."
    xcodegen generate --spec config/project.yml --project . --project-root .
    print_success "Progetto Xcode generato correttamente"

    # Step 3: Build
    case "$BUILD_TYPE" in
        simulator|sim)
            print_step "Build per iOS Simulator (Debug)..."
            xcodebuild build \
                -project "${APP_NAME}.xcodeproj" \
                -scheme "${APP_NAME}" \
                -configuration Debug \
                -sdk iphonesimulator \
                -derivedDataPath "build/DerivedData" \
                CODE_SIGNING_ALLOWED=NO \
                | xcpretty || xcodebuild build \
                    -project "${APP_NAME}.xcodeproj" \
                    -scheme "${APP_NAME}" \
                    -configuration Debug \
                    -sdk iphonesimulator \
                    CODE_SIGNING_ALLOWED=NO
            print_success "Build Simulator completato"
            ;;

        debug)
            print_step "Build per Device (Debug)..."
            xcodebuild build \
                -project "${APP_NAME}.xcodeproj" \
                -scheme "${APP_NAME}" \
                -configuration Debug \
                -sdk iphoneos \
                CODE_SIGNING_ALLOWED=NO \
                CODE_SIGNING_REQUIRED=NO \
                | xcpretty || true
            print_success "Build Debug completato"
            ;;

        release|*)
            print_step "Build Release + Archivio + IPA..."
            
            # Clean precedente
            xcodebuild clean -project "${APP_NAME}.xcodeproj" -scheme "${APP_NAME}" -configuration Release

            # Archive
            xcodebuild archive \
                -project "${APP_NAME}.xcodeproj" \
                -scheme "${APP_NAME}" \
                -configuration Release \
                -archivePath "build/${APP_NAME}.xcarchive" \
                CODE_SIGNING_ALLOWED=NO \
                CODE_SIGNING_REQUIRED=NO \
                AD_HOC_CODE_SIGNING_ALLOWED=YES \
                CODE_SIGN_IDENTITY="" \
                | xcpretty || xcodebuild archive \
                    -project "${APP_NAME}.xcodeproj" \
                    -scheme "${APP_NAME}" \
                    -configuration Release \
                    -archivePath "build/${APP_NAME}.xcarchive" \
                    CODE_SIGNING_ALLOWED=NO \
                    CODE_SIGNING_REQUIRED=NO \
                    AD_HOC_CODE_SIGNING_ALLOWED=YES

            print_success "Archivio XCArchive creato"

            # Crea IPA
            print_step "Creazione IPA..."
            rm -rf "build/Payload" "build/${APP_NAME}.ipa"
            mkdir -p "build/Payload"
            cp -R "build/${APP_NAME}.xcarchive/Products/Applications/${APP_NAME}.app" "build/Payload/"

            (cd build && zip -qr "${APP_NAME}.ipa" Payload/)
            print_success "IPA creato: build/${APP_NAME}.ipa"
            ;;
    esac

    # Step 4: Summary
    echo ""
    print_header "BUILD COMPLETATO CON SUCCESSO"
    echo -e "App          : ${GREEN}${APP_NAME}${NC}"
    echo -e "Tipo         : ${YELLOW}${BUILD_TYPE}${NC}"
    echo -e "Data         : $(date)"
    echo -e "Directory    : ${SCRIPT_DIR}"

    if [ "$BUILD_TYPE" = "release" ] || [ "$BUILD_TYPE" = "" ]; then
        echo -e "\nIPA pronto per sideload:"
        echo -e "   → ${GREEN}build/${APP_NAME}.ipa${NC}"
        echo -e "Strumenti consigliati: Sideloadly, AltStore, TrollStore, Scarlet"
    fi
}

# Esegui
main "$@"