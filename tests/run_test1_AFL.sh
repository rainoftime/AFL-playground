#!/bin/bash

# For Mac
if [ $(command uname) = "Darwin" ]; then
    if ! [ -x "$(command -v greadlink)"  ]; then
        brew install coreutils
    fi
    BIN_PATH=$(greadlink -f "$0")
    ROOT_DIR=$(dirname $(dirname $BIN_PATH))
# For Linux
else
    BIN_PATH=$(readlink -f "$0")
    ROOT_DIR=$(dirname $(dirname $BIN_PATH))
fi

if ! [ -f "${ROOT_DIR}/tool/AFLplusplus/afl-fuzz" ]; then
    cd ${ROOT_DIR}/tool/AFLplusplus
    make clean
    if [ "$(uname)" = "Darwin" ] && [ "$(uname -m)" = "arm64" ]; then
        export AFL_NO_X86=1
    fi
    make
    make install
    # Build LLVM mode if available
    if command -v llvm-config >/dev/null 2>&1 && command -v clang >/dev/null 2>&1; then
        make -f GNUmakefile source-only
    fi
fi

export AFL_PATH=${ROOT_DIR}/tool/AFLplusplus

if [ -d "${ROOT_DIR}/clang+llvm/bin"  ]; then
    export PATH=${ROOT_DIR}/clang+llvm/bin:$PATH
    export LD_LIBRARY_PATH=${ROOT_DIR}/clang+llvm/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}
fi

if ! [ -d "${ROOT_DIR}/clang+llvm/bin"  ]; then
    echo ""
    echo "Note: clang+llvm directory not found. AFL will use system clang if available."
    echo ""
    echo "If you have a custom LLVM installation, please set:"
    echo "export PATH=\$PREFIX/clang+llvm/bin:\$PATH"
    echo "export LD_LIBRARY_PATH=\$PREFIX/clang+llvm/lib:\$LD_LIBRARY_PATH"
    echo ""
fi

echo "start ..."
cd ${ROOT_DIR}/tests/test1
${ROOT_DIR}/tool/AFLplusplus/afl-clang-fast -g -O0 -fsanitize=address example1.c -o example1AFL
if [ -d "${ROOT_DIR}/tests/test1/in"  ]; then
    rm -rf in
fi
mkdir in
echo a > in/testcase
i=0
for ((i=1; i<100; i++))
do
    if ! [ -d "${ROOT_DIR}/tests/test1/out_AFL$i" ]; then
        break
    fi
done
export ASAN_OPTIONS=detect_odr_violation=0:allocator_may_return_null=1:abort_on_error=1:symbolize=0:detect_leaks=0
${ROOT_DIR}/tool/AFLplusplus/afl-fuzz -i ${ROOT_DIR}/tests/test1/in -o ${ROOT_DIR}/tests/test1/out_AFL$i -m none -d -t 5000 -- ${ROOT_DIR}/tests/test1/example1AFL @@
