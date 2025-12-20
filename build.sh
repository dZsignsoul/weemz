#!/usr/bin/env bash
# shellcheck disable=SC1091

set -euo pipefail

# Source secure utilities
. secure-utils.sh
. version.sh

if [[ "${SHOULD_BUILD}" == "yes" ]]; then
  log_info "Starting build process"

  . prepare_vscode.sh

  secure_cd vscode

  # Set memory limit based on available system resources with bounds checking
  MEMORY_LIMIT=$(get_safe_memory_limit)
  
  # Cross-platform memory availability check
  AVAILABLE_MEM=2048  # Default fallback
  if [[ "${OS_NAME}" == "linux" ]] && command -v free >/dev/null 2>&1; then
    AVAILABLE_MEM=$(free -m 2>/dev/null | awk '/^Mem:/{print $7}' || echo "2048")
  elif [[ "${OS_NAME}" == "osx" ]] && command -v vm_stat >/dev/null 2>&1; then
    # macOS memory calculation with error handling
    local vm_output
    vm_output=$(vm_stat 2>/dev/null) || {
      log_info "vm_stat failed, using default memory"
      AVAILABLE_MEM=4096
    }
    
    if [[ -n "$vm_output" ]]; then
      local pages_free=$(echo "$vm_output" | awk '/Pages free:/{gsub(/[^0-9]/, "", $3); print $3}' 2>/dev/null || echo "0")
      local page_size=$(echo "$vm_output" | awk '/page size of/{gsub(/[^0-9]/, "", $8); print $8}' 2>/dev/null || echo "4096")
      
      if [[ "$pages_free" -gt 0 && "$page_size" -gt 0 ]]; then
        AVAILABLE_MEM=$(( (pages_free * page_size) / 1024 / 1024 ))
      else
        AVAILABLE_MEM=4096
      fi
    fi
  elif [[ "${OS_NAME}" == "windows" ]]; then
    # Windows fallback - use conservative estimate
    AVAILABLE_MEM=4096
  fi
  
  if [[ $MEMORY_LIMIT -gt $AVAILABLE_MEM ]]; then
    MEMORY_LIMIT=$((AVAILABLE_MEM / 2))
    log_info "Adjusted memory limit to ${MEMORY_LIMIT}MB based on available memory"
  fi
  export NODE_OPTIONS="--max-old-space-size=${MEMORY_LIMIT}"
  log_info "Set Node.js memory limit to ${MEMORY_LIMIT}MB"

  npm run monaco-compile-check
  npm run valid-layers-check

  npm run gulp compile-build-without-mangling
  npm run gulp compile-extension-media
  npm run gulp compile-extensions-build
  npm run gulp minify-vscode

  if [[ "${OS_NAME}" == "osx" ]]; then
    # remove win32 node modules
    rm -f .build/extensions/ms-vscode.js-debug/src/win32-app-container-tokens.*.node

    # generate Group Policy definitions
    node build/lib/policies darwin

    npm run gulp "vscode-darwin-${VSCODE_ARCH}-min-ci"

    find "../VSCode-darwin-${VSCODE_ARCH}" -print0 | xargs -0 touch -c

    . ../build_cli.sh

    VSCODE_PLATFORM="darwin"
  elif [[ "${OS_NAME}" == "windows" ]]; then
    # generate Group Policy definitions
    node build/lib/policies win32

    # in CI, packaging will be done by a different job
    if [[ "${CI_BUILD}" == "no" ]]; then
      . ../build/windows/rtf/make.sh

      npm run gulp "vscode-win32-${VSCODE_ARCH}-min-ci"

      if [[ "${VSCODE_ARCH}" != "x64" ]]; then
        SHOULD_BUILD_REH="no"
        SHOULD_BUILD_REH_WEB="no"
      fi

      . ../build_cli.sh
    fi

    VSCODE_PLATFORM="win32"
  else # linux
    # remove win32 node modules
    rm -f .build/extensions/ms-vscode.js-debug/src/win32-app-container-tokens.*.node

    # in CI, packaging will be done by a different job
    if [[ "${CI_BUILD}" == "no" ]]; then
      npm run gulp "vscode-linux-${VSCODE_ARCH}-min-ci"

      find "../VSCode-linux-${VSCODE_ARCH}" -print0 | xargs -0 touch -c

      . ../build_cli.sh
    fi

    VSCODE_PLATFORM="linux"
  fi

  if [[ "${SHOULD_BUILD_REH}" != "no" ]]; then
    npm run gulp minify-vscode-reh
    npm run gulp "vscode-reh-${VSCODE_PLATFORM}-${VSCODE_ARCH}-min-ci"
  fi

  if [[ "${SHOULD_BUILD_REH_WEB}" != "no" ]]; then
    npm run gulp minify-vscode-reh-web
    npm run gulp "vscode-reh-web-${VSCODE_PLATFORM}-${VSCODE_ARCH}-min-ci"
  fi

  cd ..
fi
