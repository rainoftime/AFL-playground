#!/bin/bash

# For Mac
if [ $(command uname) = "Darwin" ]; then
    if ! [ -x "$(command -v greadlink)"  ]; then
        brew install coreutils
    fi
    BIN_PATH=$(greadlink -f "$0")
    ROOT_DIR=$(dirname $(dirname $(dirname $BIN_PATH)))
# For Linux
else
    BIN_PATH=$(readlink -f "$0")
    ROOT_DIR=$(dirname $(dirname $(dirname $BIN_PATH)))
fi

# Check if LLVM is available
USE_LLVM=0
if command -v llvm-config >/dev/null 2>&1 && command -v clang >/dev/null 2>&1; then
	USE_LLVM=1
fi

if ! [ -f "${ROOT_DIR}/tool/AFLplusplus/afl-fuzz" ]; then
	cd ${ROOT_DIR}/tool/AFLplusplus
	make clean
	if [ "$(uname)" = "Darwin" ] && [ "$(uname -m)" = "arm64" ]; then
		export AFL_NO_X86=1
	fi
	make
	make install
	# Build LLVM mode if available (AFLplusplus uses source-only mode by default)
	if [ "$USE_LLVM" = "1" ]; then
		make -f GNUmakefile source-only
	fi
fi

echo "start ..."
cd ${ROOT_DIR}/evaluation/BUILD/yara
if [ ! -d "SRC" ]; then
	git clone https://github.com/VirusTotal/yara SRC
fi

#build AFL project
export AFL_PATH=${ROOT_DIR}/tool/AFLplusplus
cd SRC
make clean
./bootstrap.sh
if [ -d "build" ]; then
	rm -rf build
fi
mkdir build
# Use afl-clang-fast if available (works with clang, doesn't require llvm-config)
if [ -f "${ROOT_DIR}/tool/AFLplusplus/afl-clang-fast" ]; then
	CC=${ROOT_DIR}/tool/AFLplusplus/afl-clang-fast CXX=${ROOT_DIR}/tool/AFLplusplus/afl-clang-fast++ CFLAGS="-g -O0" CXXFLAGS="-g -O0" ./configure --prefix=$(dirname ${BIN_PATH})/yara/SRC/build --disable-shared
# Fall back to afl-cc (unified compiler) if afl-clang-fast doesn't exist
elif [ -f "${ROOT_DIR}/tool/AFLplusplus/afl-cc" ]; then
	CC=${ROOT_DIR}/tool/AFLplusplus/afl-cc CXX=${ROOT_DIR}/tool/AFLplusplus/afl-cc CFLAGS="-g -O0" CXXFLAGS="-g -O0" ./configure --prefix=$(dirname ${BIN_PATH})/yara/SRC/build --disable-shared
# Legacy fallback (for older AFL versions)
else
	CC=${ROOT_DIR}/tool/AFLplusplus/afl-gcc CXX=${ROOT_DIR}/tool/AFLplusplus/afl-g++ CFLAGS="-g -O0" CXXFLAGS="-g -O0" ./configure --prefix=$(dirname ${BIN_PATH})/yara/SRC/build --disable-shared
fi
make
make install
