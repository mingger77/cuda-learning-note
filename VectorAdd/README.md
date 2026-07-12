# VectorAdd — 向量加法

CUDA 编程入门示例：GPU 向量加法，包含两种内存管理方式的实现。

## 文件说明

| 文件 | 内容 |
|------|------|
| `vector_add_unified_memory.cu` | 使用 CUDA **统一内存（Unified Memory）**，通过 `cudaMallocManaged` 分配内存，CPU 和 GPU 共享访问，代码最简洁。 |
| `vector_add_explicit_memory.cu` | 使用**显式内存管理**，手动调用 `cudaMalloc` / `cudaMemcpy` 在 Host 和 Device 之间传输数据，更细致地控制内存流程。 |

## 关键概念

- **统一内存**：`cudaMallocManaged` 分配，CUDA 驱动自动在 CPU 和 GPU 之间迁移数据，编程简单但可能有性能开销。
- **显式内存**：`cudaMalloc` + `cudaMemcpy`，手动管理数据传输，性能可控，是生产环境更常用的模式。
- **内核启动配置**：`<<<blocks, threads>>>`，每个线程处理一个元素的并行模式。
- **结果验证**：GPU 计算结果与 CPU 串行计算结果比较，确保正确性。

## 构建

```cmd
cd build
cmake --build . --config Debug
```

生成的可执行文件：

- `vector_add_unified_memory.exe`
- `vector_add_explicit_memory.exe`

支持可选命令行参数指定向量长度（默认 1024）：

```cmd
Debug\vector_add_unified_memory.exe 4096
```
