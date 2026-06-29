# rtc-client

基于 vtsrtc 动态库的独立客户端项目，包含 p2p_imgui（Windows ImGui 可视化客户端）和 Linux headless 命令行客户端。

## 项目结构

```
rtc-client/
├── xmake.lua                      # 构建入口
├── xmake/
│   ├── platform.lua               # 平台检测、vtsrtc 动态库链接
│   ├── dependencies.lua           # 第三方依赖（imgui, nanopb, json）
│   ├── options.lua                # 构建选项
│   ├── encoders.lua               # CUDA/编码器配置
│   ├── yolo.lua                   # YOLO 模型导出任务
│   └── targets/
│       ├── p2p_imgui.lua          # p2p_imgui 目标定义
│       └── headless.lua           # Linux headless 目标定义
├── client/                        # 客户端源码
│   ├── p2p_imgui/                 # ImGui P2P 客户端（Windows）
│   ├── rtc_camera_headless/       # 摄像头 headless 客户端（Linux）
│   ├── rtc_dual_camera_headless/  # 双摄像头 headless 客户端（Linux）
│   ├── rtc_headless_common/       # headless 公共代码
│   └── rtc_receiver_headless/     # 接收端 headless 客户端（Linux）
├── include/
│   └── c_rtc.h                    # vtsrtc C API 公共头文件
├── lib/
│   ├── vtsrtc.dll                 # vtsrtc 动态库（Windows）
│   └── vtsrtc.lib                 # vtsrtc 导入库（Windows）
├── third_party/
│   └── json/                      # nlohmann json 头文件
├── test_data/
│   └── rtc.cfg                    # 测试配置文件
└── tools/
    └── export_yolo_model.py       # YOLO 模型导出脚本
```

## 架构说明

```
┌──────────────────────────────────────────┐
│              rtc-client                   │
│  ┌─────────────┐  ┌───────────────────┐  │
│  │ p2p_imgui   │  │ headless clients  │  │
│  │ (Windows)   │  │ (Linux)           │  │
│  └──────┬──────┘  └────────┬──────────┘  │
│         │                  │              │
│         └────────┬─────────┘              │
│                  │                        │
│          include/c_rtc.h                  │
│         (C API 头文件)                    │
└─────────────────┬────────────────────────┘
                  │ 动态链接
┌─────────────────▼────────────────────────┐
│              vtsrtc.dll                   │
│   (预编译动态库，来自 rtc-solutions)       │
│   ├── WebRTC                              │
│   ├── 信令/连接管理                        │
│   ├── 音视频编解码                         │
│   └── 统计/日志                            │
└──────────────────────────────────────────┘
```

- **rtc-client** 不编译 vtsrtc 源码，只通过 `c_rtc.h` 头文件 + `vtsrtc.dll` 动态库链接。
- 需要更新 vtsrtc 时，在 `rtc-solutions` 项目中编译，将产物 `vtsrtc.dll` / `vtsrtc.lib` 拷贝到 `rtc-client/lib/`，覆盖即可。

## 编译

### 前置条件

- **Windows**: Visual Studio 2022 + xmake
- **Linux**: GCC + CUDA Toolkit + xmake

### Windows — p2p_imgui

```bash
xmake f -a x64 -m release
xmake b -v p2p_imgui
```

产物位于 `build/runtime/release/p2p_imgui.exe`，`vtsrtc.dll` 会自动复制到同级目录。

### Linux — headless 客户端

```bash
xmake f -a x64 -m release
xmake b -v rtc_camera_headless
xmake b -v rtc_dual_camera_headless
xmake b -v rtc_receiver_headless
```

产物位于 `build/runtime/`，`libvtsrtc.so` 会自动复制到同级目录。

## 运行

### 方式一：xmake run

```bash
xmake r p2p_imgui
```

### 方式二：双击 exe 运行

直接在资源管理器中双击 `build/runtime/release/p2p_imgui.exe` 即可启动。

> 注意：运行前请确保 `test_data/rtc.cfg` 已配置正确的信令服务器地址等参数。

## 依赖说明

| 依赖 | 来源 | 备注 |
|------|------|------|
| vtsrtc | `lib/` 预编译 | 动态库，含 WebRTC/spdlog/SimpleWeb |
| imgui | xmake 包管理 | 仅 p2p_imgui |
| nanopb | xmake 包管理 | protobuf 序列化 |
| nlohmann/json | `third_party/json/` | JSON 配置解析 |
| CUDA Toolkit | 系统环境 | Linux headless 客户端 |
