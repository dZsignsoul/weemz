#!/usr/bin/env bash

# Security validation script for weemz project
# Validates all security measures are properly implemented

set -euo pipefail

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

ISSUES_FOUND=0

check_passed() {
    echo -e "${GREEN}✓${NC} $1"
}

check_failed() {
    echo -e "${RED}✗${NC} $1"
    ((ISSUES_FOUND++))
}

check_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

# Check telemetry removal
check_telemetry() {
    echo "Checking telemetry removal..."
    
    if [[ -d "vscode" ]]; then
        if grep -r "TelemetryConfiguration.ON" vscode/src/ 2>/dev/null; then
            check_failed "Telemetry still enabled in source code"
        else
            check_passed "Telemetry disabled in configuration"
        fi
        
        if grep -r "publicLog.*telemetry" vscode/src/ 2>/dev/null | grep -v "return Promise.resolve()"; then
            check_failed "Active telemetry logging found"
        else
            check_passed "Telemetry logging disabled"
        fi
    else
        check_warning "VSCode source not found, skipping telemetry check"
    fi
}

# Check secure build practices
check_build_security() {
    echo "Checking build security..."
    
    if [[ -f "secure-utils.sh" ]]; then
        check_passed "Secure utilities present"
    else
        check_failed "Secure utilities missing"
    fi
    
    if [[ -f "build.sh" ]] && grep -q "secure_cd" build.sh; then
        check_passed "Build script uses secure directory changes"
    else
        check_failed "Build script not using secure practices"
    fi
    
    if [[ -f "utils.sh" ]] && grep -q "secure_apply_patch" utils.sh; then
        check_passed "Patch application is secure"
    else
        check_failed "Patch application not secure"
    fi
}

# Check dependency security
check_dependencies() {
    echo "Checking dependency security..."
    
    if [[ -f "package.json" ]]; then
        ELECTRON_VERSION=$(grep -o '"electron": "[^"]*"' package.json | cut -d'"' -f4)
        if [[ "$ELECTRON_VERSION" =~ ^(\^|~)?3[3-9]\. ]]; then
            check_passed "Electron version is secure ($ELECTRON_VERSION)"
        else
            check_failed "Electron version may be outdated ($ELECTRON_VERSION)"
        fi
        
        if grep -q "preinstall.*security-check" package.json; then
            check_passed "Pre-install security check enabled"
        else
            check_warning "Pre-install security check not configured"
        fi
    else
        check_failed "package.json not found"
    fi
}

# Check CI/CD security
check_cicd_security() {
    echo "Checking CI/CD security..."
    
    if [[ -f ".github/workflows/security-scan.yml" ]]; then
        check_passed "Security scanning workflow present"
    else
        check_failed "Security scanning workflow missing"
    fi
    
    if [[ -f ".github/workflows/stable-linux.yml" ]]; then
        if grep -q "ACTIONS_ALLOW_USE_UNSECURE_NODE_VERSION" .github/workflows/stable-linux.yml; then
            check_failed "Unsafe Node.js version allowed in CI"
        else
            check_passed "CI uses secure Node.js versions"
        fi
        
        if grep -q "STRONGER_GITHUB_TOKEN" .github/workflows/stable-linux.yml; then
            check_failed "Overprivileged tokens in CI"
        else
            check_passed "CI uses appropriate token permissions"
        fi
    fi
}

# Check Microsoft service removal
check_microsoft_services() {
    echo "Checking Microsoft service removal..."
    
    if [[ -f "product-vscodium.json" ]]; then
        MS_EXTENSIONS=$(grep -c "ms-" product-vscodium.json || echo "0")
        if [[ "$MS_EXTENSIONS" -lt 5 ]]; then
            check_passed "Microsoft extensions minimized ($MS_EXTENSIONS found)"
        else
            check_failed "Too many Microsoft extensions allowed ($MS_EXTENSIONS found)"
        fi
    else
        check_warning "VSCodium product configuration not found"
    fi
}

# Check security documentation
check_documentation() {
    echo "Checking security documentation..."
    
    if [[ -f "SECURITY.md" ]]; then
        check_passed "Security policy present"
    else
        check_failed "Security policy missing"
    fi
    
    if [[ -f "docs/security-development.md" ]]; then
        check_passed "Security development guide present"
    else
        check_failed "Security development guide missing"
    fi
}

# Main validation
main() {
    echo "=== Weemz Security Validation ==="
    echo
    
    check_telemetry
    echo
    check_build_security
    echo
    check_dependencies
    echo
    check_cicd_security
    echo
    check_microsoft_services
    echo
    check_documentation
    echo
    
    if [[ $ISSUES_FOUND -eq 0 ]]; then
        echo -e "${GREEN}=== All security checks passed! ===${NC}"
        exit 0
    else
        echo -e "${RED}=== $ISSUES_FOUND security issues found ===${NC}"
        exit 1
    fi
}

main "$@"