# Travel A2UI 快速上手

这是一个旅行规划示例。Python 服务端把模型生成的界面描述编译成 A2UI 消息，React 和 Flutter 用各自的组件渲染相同的消息。React 可以直接查看录制好的马德里行程。要发起新对话，请先[配置模型 API Key](#配置模型-api-key)。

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

在 React 中打开 **Wire**，可以对照 A2UI Express 和前端收到的 JSON。配置 Key 后，可以试试「两个人，四月去马德里玩六天，预算 2,500 美元」。

端口被占用时，Windows 可以给脚本加 `-Port 8081`，macOS、Linux 或 WSL 可以用 `PORT=8081 bash scripts/quickstart.sh react`。打开页面时使用相应端口。

## 配置模型 API Key

**A2UI 协议可以搭配不同的模型供应商。** 这份示例当前接入 Gemini，服务端读取的变量是 `GEMINI_API_KEY`。React 中的录制行程、Catalog 和 Wire 可以直接试用。发起新的模型对话时，先到 [Google AI Studio](https://aistudio.google.com/apikey) 获取 Gemini API Key，再选下面一种配置方式。

### 在页面里填写

- **React**。启动服务后，点页面顶部的 **API key** 按钮，填入 Key 并保存。
- **Flutter**。启动 Flutter 客户端后，在首次打开的 Key 页面填入，点 **Start**。

### 通过启动终端配置

在仓库根目录设置环境变量，然后在**同一个终端**运行启动脚本。这样 React 和 Flutter 都能使用服务端的 Key。如果服务已启动，先按 `Ctrl+C` 停止，再执行下面的命令。

**Windows PowerShell**

```powershell
$geminiKey = Read-Host 'Gemini API Key' -AsSecureString
$env:GEMINI_API_KEY = [System.Net.NetworkCredential]::new('', $geminiKey).Password
Remove-Variable geminiKey
.\scripts\quickstart.ps1 -Client both
```

**macOS、Linux 或 WSL（在 Bash 中执行）**

```bash
read -rsp 'Gemini API Key: ' GEMINI_API_KEY
printf '\n'
export GEMINI_API_KEY
bash scripts/quickstart.sh both
```

在提示出现后粘贴 Key，终端会隐藏输入。只跑网页端时，把最后一行里的 `both` 改成 `react`。

### 接入其他模型

当前示例的文字对话使用 Gemini Interactions API，语音使用 Gemini Live API。要换供应商，需要改造[模型调用层](apps/server/src/travel_a2ui/gemini.py)和[文字对话的工具调用流程](apps/server/src/travel_a2ui/doors/interactions/turn.py)。语音功能需要单独适配[语音入口](apps/server/src/travel_a2ui/doors/live.py)。只要服务端继续输出符合 Catalog 的 A2UI JSON，React 和 Flutter 就能沿用现有组件。[A2UI 架构说明](https://a2ui.org/concepts/overview/)

## 源码入口

- [`apps/server`](apps/server) 负责旅行 Agent、Gemini 调用和 SSE 消息流。
- [`apps/web`](apps/web) 是 React 客户端，包含 Catalog 和 Wire。
- [`apps/flutter`](apps/flutter) 是 Flutter 客户端，通过同一个 Python 服务端获取消息。
- [`catalogs/a2ui-travel`](catalogs/a2ui-travel) 定义可用组件和数据结构。

项目源自 [A2UI Labs 的 Travel A2UI 示例](https://github.com/a2ui-project/labs/tree/main/samples/travel-a2ui)。本仓库补充了中文启动说明和 Windows PowerShell 启动脚本，并按平台安装 `uvloop`。参见 [上游 README](README.upstream.md)、[架构文档](docs/architecture.md) 和 [Apache 2.0 许可证](LICENSE)。
