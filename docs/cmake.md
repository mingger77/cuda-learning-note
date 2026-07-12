--# CMake 使用指南 — CUDA Learning 项目

> 适用环境: Windows 11 + Visual Studio 2022 + CUDA 13.2

---

## 目录

1. [项目结构](#1-项目结构)
2. [CMakeLists.txt 详解](#2-cmakeliststxt-详解)
3. [构建流程](#3-构建流程)
4. [添加新文件](#4-添加新文件)
5. [常见问题](#5-常见问题)
6. [常用 CMake 命令速查](#6-常用-cmake-命令速查)

---

## 1. 项目结构

```
CUDA Learning/
├── CMakeLists.txt          # CMake 构建配置（核心文件）
├── VectorAdd/
│   └── vector_add_unified_memory.cu
├── doc/
│   └── cmake.md            # 本文档
└── build/                  # 构建输出目录（由 CMake 生成，可删除）
    ├── Debug/
    │   └── *.exe           # 编译产物
    └── *.sln / *.vcxproj   # Visual Studio 项目文件
```

---

## 2. CMakeLists.txt 详解

### 2.1 当前完整内容

```cmake
cmake_minimum_required(VERSION 3.18)
project(CUDALearning LANGUAGES CUDA CXX)

set(CMAKE_CUDA_STANDARD 17)
set(CMAKE_CUDA_STANDARD_REQUIRED ON)

set(CMAKE_CUDA_ARCHITECTURES "native")

if(MSVC)
    add_compile_options($<$<COMPILE_LANGUAGE:CUDA>:-Xcompiler=/Zc:preprocessor>)
    add_compile_options($<$<COMPILE_LANGUAGE:CXX>:/Zc:preprocessor>)
endif()

add_executable(vector_add_unified_memory VectorAdd/vector_add_unified_memory.cu)
```

### 2.2 逐行解释

| 行 | 作用 |
|----|------|
| `cmake_minimum_required(VERSION 3.18)` | 最低 CMake 版本要求（CUDA 支持需要 3.18+） |
| `project(... LANGUAGES CUDA CXX)` | 启用 CUDA 和 C++ 语言支持 |
| `CMAKE_CUDA_STANDARD 17` | 使用 C++17 标准 |
| `CMAKE_CUDA_ARCHITECTURES "native"` | 自动检测当前 GPU 架构编译（等价于 `-arch=native`） |
| `-Xcompiler=/Zc:preprocessor` | **必须** — CUDA 13.2 要求 MSVC 使用标准预处理器 |
| `add_executable(目标名 源文件)` | 定义可执行文件目标 |

### 2.3 重要配置说明

**CUDA 架构设置**

```cmake
# 自动检测本机 GPU（推荐，新手友好）
set(CMAKE_CUDA_ARCHITECTURES "native")

# 或指定具体架构
set(CMAKE_CUDA_ARCHITECTURES "75;86;90")  # Turing + Ampere + Hopper

# 或只针对特定架构
set(CMAKE_CUDA_ARCHITECTURES "86")         # 仅 RTX 30xx / A系列
```

> 查看你的 GPU 架构：`nvidia-smi` 查看显卡型号，再查对应 Compute Capability。

**为什么需要 `/Zc:preprocessor`**

CUDA 13.2 附带的 CCCL 库要求 MSVC 使用标准兼容的预处理器模式，否则编译报：
```
fatal error C1189: #error: MSVC/cl.exe with traditional preprocessor is used.
Please switch to the standard conforming preprocessor by passing /Zc:preprocessor
```

---

## 3. 构建流程

### 3.1 首次构建

**步骤 1：打开开发者命令提示符**

开始菜单 → 搜索并打开：
- **"Developer Command Prompt for VS 2022"**
- 或 **"x64 Native Tools Command Prompt for VS 2022"**（推荐，64位）

> 这个命令提示符已自动设置了 Windows SDK 路径（INCLUDE、LIB 环境变量），
> 所以链接时能找到 `kernel32.lib` 等系统库。
>
> ⚠️ 普通 cmd.exe 或 Git Bash 中直接 cmake 会因找不到 SDK 库而报错 `LNK1104`。

**步骤 2：配置和编译**

```cmd
cd D:\software-temp\CUDA Learning\build
cmake -G "Visual Studio 17 2022" -A x64 ..
cmake --build . --config Debug
```

- `-G "Visual Studio 17 2022"`：指定使用 VS 2022 生成器（生成 `.sln` 解决方案文件）
- `-A x64`：目标平台为 64 位
- `..`：CMakeLists.txt 所在目录
- `--config Debug`：Debug 模式编译（可选 `Release`）

**步骤 3：运行**

```cmd
Debug\vector_add_unified_memory.exe
```

### 3.2 增量编译（修改源码后）

只改了 `.cu` 源码，没动 CMakeLists.txt：

```cmd
cd D:\software-temp\CUDA Learning\build
cmake --build . --config Debug
```

CMake 会自动检测变更，只重新编译修改过的文件。

### 3.3 修改 CMakeLists.txt 后

改了 CMakeLists.txt（比如添加了新文件）：

```cmd
cd D:\software-temp\CUDA Learning\build
cmake ..                       # 重新配置（检测到 CMakeLists.txt 变更）
cmake --build . --config Debug # 编译
```

**不需要删除 build 目录。**

### 3.4 什么时候需要删除 build 目录

仅在以下情况需要：

- 更换生成器（如 Ninja → Visual Studio）
- CMake 缓存损坏
- 想彻底干净重来

```cmd
rmdir /s build
mkdir build
cd build
```

---

## 4. 添加新文件

### 4.1 添加独立的 CUDA 示例（推荐）

每个 `.cu` 文件编译成一个独立的 exe：

```cmake
add_executable(vector_add_unified_memory VectorAdd/vector_add_unified_memory.cu)
add_executable(matrix_mul               examples/matrix_mul.cu)
add_executable(hello_gpu                examples/hello_gpu.cu)
```

编译后每个目标生成一个 exe，互不干扰。

### 4.2 添加多个源文件到同一个目标

```cmake
add_executable(my_project
    src/main.cu
    src/kernel.cu
    src/utils.cu
)
```

### 4.3 指定 exe 名称

```cmake
# 方法一：目标名即 exe 名（最常用）
add_executable(my_app src/main.cu)    # → my_app.exe

# 方法二：目标名和 exe 名分开
add_executable(foo src/main.cu)
set_target_properties(foo PROPERTIES OUTPUT_NAME "my_app")  # → my_app.exe

# 方法三：指定输出目录
set_target_properties(foo PROPERTIES
    RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin")
```

---

## 5. 常见问题

### Q1: 报错 `fatal error C1189` 关于 preprocessor

**原因：** CUDA 13.2 要求 MSVC 标准预处理器。
**解决：** 在 CMakeLists.txt 中添加：
```cmake
if(MSVC)
    add_compile_options($<$<COMPILE_LANGUAGE:CUDA>:-Xcompiler=/Zc:preprocessor>)
    add_compile_options($<$<COMPILE_LANGUAGE:CXX>:/Zc:preprocessor>)
endif()
```

### Q2: 报错 `LNK1104: cannot open file 'kernel32.lib'`

**原因：** 在普通 cmd 或 Git Bash 中运行 cmake，缺少 Windows SDK 环境变量。
**解决：** 必须从 **"x64 Native Tools Command Prompt for VS 2022"** 中运行 cmake。

### Q3: 添加新 `.cu` 文件后，cmake 检测不到

**原因：** 使用 `file(GLOB ...)` 时 CMake 不会自动检测新文件。
**解决：** 每次添加新文件后显式运行 `cmake ..` 重新配置，或者在 CMakeLists.txt 中明确列出每个源文件。

### Q4: Debug 和 Release 模式

```cmd
cmake --build . --config Debug      # 调试模式（含调试符号，方便调试）
cmake --build . --config Release    # 发布模式（开启优化，运行更快）
```

---

## 6. 常用 CMake 命令速查

| 命令 | 作用 |
|------|------|
| `cmake ..` | 在 build 目录中配置项目 |
| `cmake -G "Visual Studio 17 2022" -A x64 ..` | 指定 VS 2022 生成器配置 |
| `cmake --build . --config Debug` | 编译（Debug 模式） |
| `cmake --build . --config Release` | 编译（Release 模式） |
| `cmake --build . --clean-first` | 先清理再编译 |
| `cmake -L .` | 查看当前所有 CMake 变量 |

### 快捷批处理脚本

在项目根目录创建 `build_all.bat`：

```batch
@echo off
call "C:\Program Files\Microsoft Visual Studio\2022\Community\VC\Auxiliary\Build\vcvars64.bat"
cd /d "%~dp0build"
cmake -G "Visual Studio 17 2022" -A x64 ..
cmake --build . --config Debug
echo.
echo Build complete! Running...
echo.
Debug\vector_add_unified_memory.exe
pause
```

> 双击运行即可一步完成配置 → 编译 → 运行。
