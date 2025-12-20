#!/usr/bin/env bash

# Secure patch application for weemz project
# Validates patches before application and prevents malicious code execution

set -euo pipefail

# Source secure utilities
. secure-utils.sh

# Apply telemetry removal patches
apply_telemetry_patches() {
    log_info "Applying telemetry removal patches"
    
    # Apply complete telemetry removal
    secure_apply_patch "patches/telemetry-complete.patch"
    
    # Verify telemetry is disabled
    if grep -r "TelemetryConfiguration.ON" vscode/src/ 2>/dev/null; then
        log_error "Telemetry still enabled after patch"
        return 1
    fi
    
    log_info "Telemetry completely removed"
}

# Apply branding patches
apply_branding_patches() {
    log_info "Applying branding patches"
    
    secure_apply_patch "patches/brand.patch"
    secure_apply_patch "patches/binary-name.patch"
    
    log_info "Branding patches applied"
}

# Apply security patches
apply_security_patches() {
    log_info "Applying security patches"
    
    secure_apply_patch "patches/disable-signature-verification.patch"
    secure_apply_patch "patches/disable-cloud.patch"
    secure_apply_patch "patches/disable-copilot.patch"
    
    log_info "Security patches applied"
}

# Main patch application
main() {
    if [[ $# -eq 0 ]]; then
        log_error "Usage: $0 <patch_type>"
        log_error "Types: telemetry, branding, security, all"
        exit 1
    fi
    
    case "$1" in
        telemetry)
            apply_telemetry_patches
            ;;
        branding)
            apply_branding_patches
            ;;
        security)
            apply_security_patches
            ;;
        all)
            apply_telemetry_patches
            apply_branding_patches
            apply_security_patches
            ;;
        *)
            log_error "Unknown patch type: $1"
            exit 1
            ;;
    esac
    
    log_info "Patch application completed successfully"
}

main "$@"