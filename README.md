# Travel A2UI 快速上手

这是一个旅行规划示例。Python 服务端通过 Gemini 生成 A2UI 消息，React 和 Flutter 用各自的组件渲染相同的消息。React 可以直接查看录制好的马德里行程；准备好 Gemini API Key 后，就可以发起新对话。

## 准备环境

| 工具 | 用途 |
| --- | --- |
| Git | 下载源码 |
| Python 3.11+ | 启动 Python 服务端 |
| Node.js 22.12+（建议使用 LTS） | 构建 React 网页端 |
| Flutter 3.47+ | 构建 Flutter 网页端，只跑 React 时可跳过 |

```bash
git clone https://github.com/antz-H/travel-a2ui-quickstart.git
cd travel-a2ui-quickstart
```

## Windows PowerShell

```powershell
# 只启动 React
.\scripts\quickstart.ps1 -Client react

# 同时启动 React 和 Flutter，运行其中一条命令即可
.\scripts\quickstart.ps1 -Client both
```

## macOS、Linux 或 WSL

```bash
# 只启动 React
bash scripts/quickstart.sh react

# 同时启动 React 和 Flutter，运行其中一条命令即可
bash scripts/quickstart.sh both
```

只构建 Flutter 时把 `react` 换成 `flutter`。第一次运行会创建 `.venv`、安装依赖并构建选中的客户端。服务器在当前终端前台运行，按 `Ctrl+C` 停止。

## 打开示例

| 页面 | 地址 | 体验内容 |
| --- | --- | --- |
| React | [localhost:8080](http://127.0.0.1:8080/) | 录制的行程、**Catalog** 组件示例、**Wire** 协议检查器 |
| Flutter | [localhost:8080/flutter/](http://127.0.0.1:8080/flutter/) | 在浏览器中运行的手机布局 |
| 健康检查 | [localhost:8080/api/healthz](http://127.0.0.1:8080/api/healthz) | 返回包含 `"ok": true` 的 JSON |

在 React 中打开 **Wire**，可以对照 A2UI Express 和前端收到的 JSON。要在任一客户端开始新的 Gemini 对话，请从 [Google AI Studio](https://aistudio.google.com/apikey) 获取 Key，并在页面中输入。可以试试「两个人，四月去马德里玩六天，预算 2,500 美元」。

端口被占用时，Windows 可以给脚本加 `-Port 8081`，macOS、Linux 或 WSL 可以用 `PORT=8081 bash scripts/quickstart.sh react`。打开页面时使用相应端口。

## 源码入口

- [`apps/server`](apps/server) 负责旅行 Agent、Gemini 调用和 SSE 消息流。
- [`apps/web`](apps/web) 是 React 客户端，包含 Catalog 和 Wire。
- [`apps/flutter`](apps/flutter) 是 Flutter 客户端，通过同一个 Python 服务端获取消息。
- [`catalogs/a2ui-travel`](catalogs/a2ui-travel) 定义可用组件和数据结构。

项目源自 [A2UI Labs 的 Travel A2UI 示例](https://github.com/a2ui-project/labs/tree/main/samples/travel-a2ui)。本仓库补充了中文启动说明和 Windows PowerShell 启动脚本，并按平台安装 `uvloop`。参见 [上游 README](README.upstream.md)、[架构文档](docs/architecture.md) 和 [Apache 2.0 许可证](LICENSE)。
