# AFL Fuzzing Evaluation

AFL++ fuzzer and evaluation subjects for fuzzing research. AFL++ automatically builds when needed.

## Quick Start

### 1. Install Dependencies

**Linux (Ubuntu/Debian):**
```sh
sudo apt-get install git build-essential python3 cmake tmux libtool automake autoconf autotools-dev m4 autopoint help2man bison flex texinfo zlib1g-dev libexpat1-dev libfreetype6 libfreetype6-dev wget
```

**macOS:**
```sh
brew install llvm
```

Build aflplusplus

```sh
cd tool/AFLplusplus
bash build_aflpp.sh
```

### 2. Run Simple Tests

```sh
# Test 1: Uncontrolled recursion
cd tests && ./run_test1_AFL.sh

# Test 2: Uncontrolled memory allocation
cd tests && ./run_test2_AFL.sh
```

### 3. Run Evaluation Subjects

**Build a subject:**
```sh
cd evaluation/BUILD
./build_<subject>.sh  # e.g., ./build_exiv2.sh
```

**Fuzz a subject:**
```sh
cd evaluation/FUZZ
./run_AFL_<subject>.sh  # e.g., ./run_AFL_exiv2.sh
```

**Results:** Check `out_AFL1/` for `crashes/`, `hangs/`, and `queue/` directories.

## Available Subjects

| Subject | Description |
|---------|-------------|
| exiv2 | Image metadata library |
| flex | Fast lexical analyzer generator |
| jasper | JPEG-2000 codec library |
| libsass | Sass compiler library |
| mjs | Embedded JavaScript engine |
| nasm | Netwide Assembler |
| openjpeg | JPEG 2000 codec library |
| yaml-cpp | YAML parser and emitter |
| yara | Pattern matching tool |

Additional subjects: `bento4`, `cxxfilt`, `libming`, `nm`, `readelf`

## Manual AFL++ Build

AFL++ builds automatically, but to build manually:

```sh
cd tool/AFLplusplus
./build_aflpp.sh
```

## Platform Support

- **Linux**: Full support (recommended)
- **macOS x86**: Limited support
- **macOS Apple Silicon**: Supported with LLVM installed

## Publications

If you use this repository in your research, please cite:

```
@inproceedings{wen2020memlock,
  Author = {Wen, Cheng and Wang, Haijun and Li, Yuekang and Qin, Shengchao and Liu, Yang and Xu, Zhiwu and Chen, Hongxu and Xie, Xiaofei and Pu, Geguang and Liu, Ting},
  Title = {MemLock: Memory Usage Guided Fuzzing},
  Booktitle = {2020 IEEE/ACM 42nd International Conference on Software Engineering},
  Year = {2020},
  Address = {Seoul, South Korea}
}
```

