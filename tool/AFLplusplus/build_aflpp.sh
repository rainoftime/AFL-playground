#!/bin/bash
# Build script for AFLplusplus (supports macOS and Linux/Ubuntu)

set -e

OS=$(uname -s)
echo "[*] Building AFLplusplus on $OS..."

# Find llvm-config - try common locations and PATH
if [ -n "$LLVM_CONFIG" ]; then
    echo "[*] Using LLVM_CONFIG from environment: $LLVM_CONFIG"
elif command -v llvm-config >/dev/null 2>&1; then
    export LLVM_CONFIG=$(command -v llvm-config)
    echo "[*] Found llvm-config in PATH: $LLVM_CONFIG"
elif command -v llvm-config-18 >/dev/null 2>&1; then
    export LLVM_CONFIG=$(command -v llvm-config-18)
    echo "[*] Found llvm-config-18 in PATH: $LLVM_CONFIG"
elif command -v llvm-config-16 >/dev/null 2>&1; then
    export LLVM_CONFIG=$(command -v llvm-config-16)
    echo "[*] Found llvm-config-16 in PATH: $LLVM_CONFIG"
elif command -v llvm-config-14 >/dev/null 2>&1; then
    export LLVM_CONFIG=$(command -v llvm-config-14)
    echo "[*] Found llvm-config-14 in PATH: $LLVM_CONFIG"
else
    # macOS: Try Homebrew locations
    if [ "$OS" = "Darwin" ] && command -v brew >/dev/null 2>&1; then
        HOMEBREW_PREFIX=$(brew --prefix)
        if [ -f "$HOMEBREW_PREFIX/bin/llvm-config" ]; then
            export LLVM_CONFIG="$HOMEBREW_PREFIX/bin/llvm-config"
            echo "[*] Found llvm-config at: $LLVM_CONFIG"
        else
            # Try to find any llvm-config in Homebrew Cellar
            LLVM_CONFIG_PATH=$(find "$HOMEBREW_PREFIX/Cellar" -name llvm-config -type f 2>/dev/null | head -1)
            if [ -n "$LLVM_CONFIG_PATH" ]; then
                export LLVM_CONFIG="$LLVM_CONFIG_PATH"
                echo "[*] Found llvm-config at: $LLVM_CONFIG"
            fi
        fi
    fi
    
    # If still not found, error out
    if [ -z "$LLVM_CONFIG" ] || [ ! -f "$LLVM_CONFIG" ]; then
        echo "[-] Error: Could not find llvm-config"
        if [ "$OS" = "Darwin" ]; then
            echo "[-] Please install LLVM: brew install llvm"
        else
            echo "[-] Please install LLVM: sudo apt-get install llvm-18 llvm-18-dev clang-18"
            echo "[-] Or: sudo apt-get install llvm llvm-dev clang"
        fi
        echo "[-] Or set LLVM_CONFIG environment variable"
        exit 1
    fi
fi

# Verify llvm-config works
if ! "$LLVM_CONFIG" --version >/dev/null 2>&1; then
    echo "[-] Error: llvm-config at $LLVM_CONFIG is not working"
    exit 1
fi

# Set up compiler based on OS
if [ "$OS" = "Darwin" ]; then
    # macOS: Use Homebrew clang if available
    if command -v brew >/dev/null 2>&1; then
        HOMEBREW_PREFIX=$(brew --prefix)
        if [ -f "$HOMEBREW_PREFIX/opt/llvm/bin/clang" ]; then
            export CC="$HOMEBREW_PREFIX/opt/llvm/bin/clang"
            export CXX="$HOMEBREW_PREFIX/opt/llvm/bin/clang++"
            export PATH="$HOMEBREW_PREFIX/opt/llvm/bin:$PATH"
            echo "[*] Using Homebrew clang: $CC"
        else
            export CC=clang
            export CXX=clang++
            echo "[*] Using system clang: $(command -v clang 2>/dev/null || echo "clang")"
        fi
    else
        export CC=clang
        export CXX=clang++
    fi
else
    # Linux: Use system clang
    export CC=clang
    export CXX=clang++
    echo "[*] Using system clang: $(command -v clang 2>/dev/null || echo "clang")"
fi

echo "[*] Using LLVM_CONFIG: $LLVM_CONFIG"
echo "[*] LLVM version: $($LLVM_CONFIG --version)"
echo "[*] Using CC: $CC"
echo "[*] Using CXX: $CXX"

# Check if we need to configure shared memory (macOS)
if [ "$OS" = "Darwin" ]; then
    echo "[*] macOS detected - you may need to run 'sudo ./afl-system-config' to configure shared memory"
fi

# Build source-only mode (for source code fuzzing)
echo "[*] Building AFLplusplus (source-only mode)..."
make -f GNUmakefile source-only

echo "[+] Build complete!"
echo "[*] You can now use afl-cc to compile your targets:"
echo "    CC=\$(pwd)/afl-cc CXX=\$(pwd)/afl-c++ ./configure"
echo "    make"


