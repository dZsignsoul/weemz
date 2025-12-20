#!/usr/bin/env bash

# Source secure utilities
. secure-utils.sh

# Validate required environment variables
for var in APP_NAME BINARY_NAME; do
    if [[ -z "${!var:-}" ]]; then
        log_error "Required environment variable $var is not set"
        exit 1
    fi
    validate_var "$var" "${!var}" || exit 1
done

APP_NAME="${APP_NAME}"
APP_NAME_LC="$( echo "${APP_NAME}" | awk '{print tolower($0)}' )"
ASSETS_REPOSITORY="${ASSETS_REPOSITORY:-VSCodium/vscodium}"
BINARY_NAME="${BINARY_NAME}"
GH_REPO_PATH="${GH_REPO_PATH:-VSCodium/vscodium}"
ORG_NAME="${ORG_NAME:-VSCodium}"
TUNNEL_APP_NAME="${TUNNEL_APP_NAME:-"${BINARY_NAME}-tunnel"}"

# Validate all variables with appropriate types
for var in APP_NAME APP_NAME_LC BINARY_NAME; do
    validate_var "$var" "${!var}" 100 || exit 1
done

for var in ASSETS_REPOSITORY GH_REPO_PATH; do
    validate_var "$var" "${!var}" 100 "repo" || exit 1
done

for var in ORG_NAME TUNNEL_APP_NAME; do
    validate_var "$var" "${!var}" 100 || exit 1
done

# Secure patch application function with atomic operations
apply_patch() {
  local patch_file="$1"
  local quiet="${2:-}"
  
  if [[ -z "$quiet" ]]; then
    log_info "Applying patch: $patch_file"
  fi
  
  # Create backup before applying
  local backup_dir=".patch_backups/$(date +%s)"
  mkdir -p "$backup_dir"
  
  # Store current state
  git stash push -m "Pre-patch backup $(basename "$patch_file")" || true
  
  if secure_apply_patch "$patch_file"; then
    log_info "Successfully applied patch: $patch_file"
    return 0
  else
    log_error "Failed to apply patch: $patch_file, rolling back"
    git stash pop || true
    return 1
  fi
}

exists() { type -t "$1" &> /dev/null; }

is_gnu_sed() {
  sed --version &> /dev/null
}

replace() {
  local pattern="$1"
  local file="$2"
  local backup="${file}.backup.$(date +%s)"
  
  # Create backup before modification
  cp "$file" "$backup" || {
    log_error "Failed to create backup for $file"
    return 1
  }
  
  if is_gnu_sed; then
    sed -i -E "${pattern}" "${file}" || {
      log_error "sed operation failed, restoring backup"
      mv "$backup" "$file"
      return 1
    }
  else
    sed -i '' -E "${pattern}" "${file}" || {
      log_error "sed operation failed, restoring backup"
      mv "$backup" "$file"
      return 1
    }
  fi
  
  # Remove backup on success
  rm -f "$backup"
}

if ! exists gsed; then
  if is_gnu_sed; then
    function gsed() {
      local file="${!#}"
      local backup="${file}.backup.$(date +%s)"
      
      # Create backup
      cp "$file" "$backup" || {
        log_error "Failed to create backup for $file"
        return 1
      }
      
      sed -i -E "$@" || {
        log_error "gsed operation failed, restoring backup"
        mv "$backup" "$file"
        return 1
      }
      
      # Remove backup on success
      rm -f "$backup"
    }
  else
    function gsed() {
      local file="${!#}"
      local backup="${file}.backup.$(date +%s)"
      
      # Create backup
      cp "$file" "$backup" || {
        log_error "Failed to create backup for $file"
        return 1
      }
      
      sed -i '' -E "$@" || {
        log_error "gsed operation failed, restoring backup"
        mv "$backup" "$file"
        return 1
      }
      
      # Remove backup on success
      rm -f "$backup"
    }
  fi
fi
