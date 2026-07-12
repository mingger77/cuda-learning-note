# ErrorCheck — CUDA 错误检查

展示 CUDA 编程中三种常见的错误检查方式。

## 文件说明

| 文件 | 内容 |
|------|------|
| `error_check_with_macro.cu` | 使用宏 `CUDA_CHECK` 封装 CUDA API 调用，自动检查返回值并打印错误信息（文件 + 行号），是最推荐的工程实践。 |
| `self_made_error_check.cu` | 手动检查每个 CUDA API 的返回值，展示了 `cudaGetErrorString` 的用法，适合理解错误码机制。 |
| `kernel_error_check.cu` | 专门检查内核（Kernel）启动和执行阶段的错误，演示 `cudaGetLastError` 和 `cudaDeviceSynchronize` 的区别。 |

## 关键概念

| API | 用途 |
|-----|------|
| `cudaGetLastError()` | 获取最近一次内核启动的错误（同步错误），不会阻塞等待内核执行。 |
| `cudaDeviceSynchronize()` | 等待设备完成所有操作，捕获内核执行期间的异步错误。 |
| `cudaGetErrorString(err)` | 将错误码转换为可读的错误描述。 |

## 构建

```cmd
cd build
cmake --build . --config Debug
```

生成的可执行文件：

- `error_check_with_macro.exe`
- `self_made_error_check.exe`
- `kernel_error_check.exe`
