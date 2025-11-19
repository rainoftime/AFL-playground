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

if ! [ -f "${ROOT_DIR}/tool/AFLplusplus/afl-fuzz" ]; then
	cd ${ROOT_DIR}/tool/AFLplusplus
	make clean
	make
	make install
fi

export AFL_PATH=${ROOT_DIR}/tool/AFLplusplus

if ! [ -d "${ROOT_DIR}/evaluation/BUILD/libming/SRC/build/bin" ]; then
	${ROOT_DIR}/evaluation/BUILD/build_libming.sh
fi
echo "start ..."
cd ${ROOT_DIR}/evaluation/FUZZ
if ! [ -d "${ROOT_DIR}/evaluation/FUZZ/libming" ]; then
	mkdir libming
fi
cd libming
i=0
for ((i=1; i<100; i++))
do
	if ! [ -d "${ROOT_DIR}/evaluation/FUZZ/libming/out_AFL$i" ]; then
		break
	fi
done
${ROOT_DIR}/tool/AFLplusplus/afl-fuzz -i ${ROOT_DIR}/evaluation/BUILD/libming/SEED/ -o out_AFL$i -m none -d --  ${ROOT_DIR}/evaluation/BUILD/libming/SRC/build/bin/swftophp @@
