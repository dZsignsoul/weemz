#!/usr/bin/env bash

# Secure utilities for weemz build system
# Implements input validation, sanitization, and secure practices

set -euo pipefail  # Strict error handling without debug output

# Security constants
readonly ALLOWED_CHARS_REGEX='^[a-zA-Z0-9._/-]+$'
readonly ALLOWED_PATH_REGEX='^[a-zA-Z0-9._/:-]+$'
readonly ALLOWED_REPO_REGEX='^[a-zA-Z0-9._/-]+$'
readonly MAX_PATH_LENGTH=255
readonly PATCH_WHITELIST_DIR="patches"
readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly PROJECT_ROOT="$SCRIPT_DIR"
readonly ALLOWED_PATHS=("$PROJECT_ROOT" "$PROJECT_ROOT/vscode" "$PROJECT_ROOT/patches")

# Logging without exposing sensitive data
log_info() {
    echo "[INFO] $(date '+%Y-%m-%d %H:%M:%S'): $*" >&2
}

log_error() {
    echo "[ERROR] $(date '+%Y-%m-%d %H:%M:%S'): $*" >&2
}

# Validate and sanitize input variables
validate_var() {
    local var_name="$1"
    local var_value="$2"
    local max_length="${3:-50}"
    local var_type="${4:-default}"  # default, path, or repo
    
    if [[ -z "$var_value" ]]; then
        log_error "Variable $var_name is empty"
        return 1
    fi
    
    if [[ ${#var_value} -gt $max_length ]]; then
        log_error "Variable $var_name exceeds maximum length of $max_length"
        return 1
    fi
    
    # Use appropriate regex based on variable type
    local regex="$ALLOWED_CHARS_REGEX"
    if [[ "$var_type" == "path" ]]; then
        regex="$ALLOWED_PATH_REGEX"
    elif [[ "$var_type" == "repo" ]]; then
        regex="$ALLOWED_REPO_REGEX"
    fi
    
    if [[ ! "$var_value" =~ $regex ]]; then
        log_error "Variable $var_name contains invalid characters for type $var_type"
        return 1
    fi
    
    return 0
}

# Secure directory change with validation
secure_cd() {
    local target_dir="$1"
    
    if [[ ! -d "$target_dir" ]]; then
        log_error "Directory does not exist: $target_dir"
        return 1
    fi
    
    if [[ -L "$target_dir" ]]; then
        log_error "Directory is a symlink: $target_dir"
        return 1
    fi
    
    local real_path
    real_path=$(realpath "$target_dir")
    
    if [[ ${#real_path} -gt $MAX_PATH_LENGTH ]]; then
        log_error "Path too long: $real_path"
        return 1
    fi
    
    # Validate path is within allowed boundaries
    local path_allowed=false
    for allowed_path in "${ALLOWED_PATHS[@]}"; do
        if [[ "$real_path" == "$allowed_path"* ]]; then
            path_allowed=true
            break
        fi
    done
    
    if [[ "$path_allowed" != "true" ]]; then
        log_error "Path outside allowed boundaries: $real_path"
        return 1
    fi
    
    cd "$real_path" || {
        log_error "Failed to change directory to: $real_path"
        return 1
    }
    
    log_info "Changed directory to: $real_path"
}

# Secure patch application with validation and integrity checking
secure_apply_patch() {
    local patch_file="$1"
    
    # Validate patch file exists and is in whitelist directory
    if [[ ! -f "$patch_file" ]]; then
        log_error "Patch file does not exist: $patch_file"
        return 1
    fi
    
    local patch_dir
    patch_dir=$(dirname "$patch_file")
    if [[ ! "$patch_dir" =~ $PATCH_WHITELIST_DIR ]]; then
        log_error "Patch file not in allowed directory: $patch_file"
        return 1
    fi
    
    # Check for malicious patterns in patch content
    if grep -qE '(rm -rf|sudo|chmod 777|eval|exec|system\(|shell_exec)' "$patch_file"; then
        log_error "Patch contains potentially malicious patterns: $patch_file"
        return 1
    fi
    
    # Validate patch content
    if ! git apply --check --ignore-whitespace "$patch_file" 2>/dev/null; then
        log_error "Patch validation failed: $patch_file"
        return 1
    fi
    
    # Create backup
    local backup_file="${patch_file}.backup.$(date +%s)"
    cp "$patch_file" "$backup_file"
    
    # Apply variable substitutions securely
    local temp_patch
    temp_patch=$(mktemp)
    cp "$patch_file" "$temp_patch"
    
    # Validate required variables
    for var in APP_NAME APP_NAME_LC BINARY_NAME; do
        if [[ -z "${!var:-}" ]]; then
            log_error "Required variable $var is not set"
            rm -f "$temp_patch"
            return 1
        fi
        validate_var "$var" "${!var}" || {
            rm -f "$temp_patch"
            return 1
        }
    done
    
    # Secure variable substitution using printf instead of sed
    while IFS= read -r line; do
        line="${line//!!APP_NAME!!/$APP_NAME}"
        line="${line//!!APP_NAME_LC!!/$APP_NAME_LC}"
        line="${line//!!BINARY_NAME!!/$BINARY_NAME}"
        line="${line//!!RELEASE_VERSION!!/${RELEASE_VERSION:-}}"
        printf '%s\n' "$line"
    done < "$patch_file" > "$temp_patch"
    
    # Apply patch
    if git apply --ignore-whitespace "$temp_patch"; then
        log_info "Successfully applied patch: $patch_file"
        rm -f "$temp_patch"
        return 0
    else
        log_error "Failed to apply patch: $patch_file"
        rm -f "$temp_patch"
        return 1
    fi
}

# Secure memory allocation based on system resources
get_safe_memory_limit() {
    local available_mem
    if command -v free >/dev/null 2>&1; then
        available_mem=$(free -m | awk '/^Mem:/{print $7}')
    elif [[ -f /proc/meminfo ]]; then
        available_mem=$(awk '/MemAvailable/{print int($2/1024)}' /proc/meminfo)
    else
        # Conservative default
        available_mem=2048
    fi
    
    # Use 50% of available memory, max 8GB, min 1GB
    local safe_limit=$((available_mem / 2))
    if [[ $safe_limit -gt 8192 ]]; then
        safe_limit=8192
    elif [[ $safe_limit -lt 1024 ]]; then
        safe_limit=1024
    fi
    
    echo "$safe_limit"
}

# Export secure functions
export -f log_info log_error validate_var secure_cd secure_apply_patch get_safe_memory_limit