#!/bin/bash
# =============================================================================
# iOS Project Manager - Automatic XcodeGen Initializer & Cleaner
# =============================================================================

set -euo pipefail

# Colors
GREEN='\033[0;32m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# Configurable configuration filename inside the config/ folder
CONFIG_NAME="project.yml"
CONFIG_DIR="config"

print_header() {
    echo -e "${CYAN}====================================================${NC}"
    echo -e "${CYAN} iOS Project Manager - XcodeGen System${NC}"
    echo -e "${CYAN}====================================================${NC}"
}

print_usage() {
    echo -e "Usage:"
    echo -e "  $0 [command]"
    echo ""
    echo -e "Commands:"
    echo -e "  ${GREEN}init | generate${NC}   Initialize and generate the Xcode project from config"
    echo -e "  ${RED}clean${NC}             Remove Xcode project, workspace, and build folders for a clean git push"
    echo -e "  ${YELLOW}status${NC}            Check current configuration and generated files"
}

# Ensure XcodeGen is installed
check_dependencies() {
    if ! command -v xcodegen &> /dev/null; then
        echo -e "${RED}✗ Error: XcodeGen is not installed.${NC}"
        echo -e "Please install it using Homebrew: ${YELLOW}brew install xcodegen${NC}"
        exit 1
    fi
}

# Initialize / Generate .xcodeproj
init_project() {
    check_dependencies
    
    local spec_path="${CONFIG_DIR}/${CONFIG_NAME}"
    
    if [ ! -f "${spec_path}" ]; then
        echo -e "${RED}✗ Error: Configuration file not found at ${spec_path}${NC}"
        exit 1
    fi
    
    echo -e "\n${YELLOW}[*] Generating Xcode project using spec: ${spec_path}...${NC}"
    
    xcodegen generate --spec "${spec_path}" --project . --project-root .
    
    echo -e "${GREEN}✓ Xcode project successfully generated in root!${NC}"
}

# Clean project files for clean git push
clean_project() {
    echo -e "\n${RED}[!] Cleaning generated Xcode files and build artifacts...${NC}"
    
    # Files/directories to remove
    local items_to_clean=(
        "*.xcodeproj"
        "*.xcworkspace"
        "build/"
        "DerivedData/"
    )
    
    for item in "${items_to_clean[@]}"; do
        # Use find to locate files matching the pattern in root directory only
        find . -maxdepth 1 -name "${item}" -exec rm -rf {} + 2>/dev/null || true
    done
    
    echo -e "${GREEN}✓ Project cleaned successfully! You can now safely push to git.${NC}"
}

# Print status of configuration and project files
status_project() {
    local spec_path="${CONFIG_DIR}/${CONFIG_NAME}"
    echo -e "\nConfiguration Name  : ${YELLOW}${CONFIG_NAME}${NC}"
    echo -e "Configuration Path  : ${YELLOW}${spec_path}${NC}"
    
    if [ -f "${spec_path}" ]; then
        echo -e "Spec File Exist     : ${GREEN}Yes${NC}"
    else
        echo -e "Spec File Exist     : ${RED}No${NC}"
    fi
    
    # Check for generated xcodeproj in root
    local projects=$(find . -maxdepth 1 -name "*.xcodeproj")
    if [ -n "${projects}" ]; then
        echo -e "Generated Projects  : ${GREEN}${projects}${NC}"
    else
        echo -e "Generated Projects  : ${RED}None${NC}"
    fi
}

# Main Execution
main() {
    print_header
    
    local command="${1:-}"
    
    case "${command}" in
        init|generate)
            init_project
            ;;
        clean)
            clean_project
            ;;
        status)
            status_project
            ;;
        help|*)
            print_usage
            ;;
    esac
}

main "$@"
