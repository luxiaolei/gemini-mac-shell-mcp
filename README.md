# Gemini Mac Shell MCP

A local **stdio MCP server for Gemini Tasks on macOS**. Run shell commands on your Mac and get stdout, stderr and exit status in the task. Install with `./install.sh`, then enter the printed launcher path in **Customize → Connectors → Custom → Local MCP** in the Gemini Mac app.

让 Gemini Mac App 在 **Task** 对话中调用本机命令，并读取退出码、标准输出和标准错误。Gemini 通过标准输入输出（stdio）启动这个 MCP 服务，无需开放网络端口。

## 安装

适用于 Apple Silicon 和 Intel Mac。需要 Node.js 22 或更高版本。使用 Homebrew 时可先运行 `brew install node`。然后在终端执行：

```sh
git clone https://github.com/luxiaolei/gemini-mac-shell-mcp.git
cd gemini-mac-shell-mcp
./install.sh
```

安装器校验仓库自带的 bundle，使用当前账号写入 Homebrew 前缀，并打印启动器和配置文件的绝对路径。Apple Silicon 默认使用 `/opt/homebrew`，Intel 默认使用 `/usr/local`。如需指定其他位置，使用 `PREFIX=/absolute/prefix ./install.sh`，该前缀下须已有 `bin/node`。

## 在 Gemini 中连接

1. 打开 Gemini Mac App，进入 **Customize → Connectors → Custom → Local MCP**。
2. **Name** 填 `xlMini Shell`，**Description** 可填“运行本机命令并返回输出”。**Command** 填安装器打印的绝对路径，Apple Silicon 通常为 `/opt/homebrew/bin/xlmini-task-mcp`，Intel 通常为 `/usr/local/bin/xlmini-task-mcp`。保持 **Allow full file access** 关闭。
3. 点 **Next**，阅读权限说明后点 **Connect**。新建对话，选择 **Task**，输入 `@` 并选中 **xlMini Shell**。
4. 发送“用 xlMini Shell 运行 `/usr/bin/cksum /bin/ls`，返回实际输出和退出码”。在 **Run shell.exec?** 提示中核对操作，再选择 **Allow** 或 **Cancel**。允许后，可用终端执行同一命令核对校验值。

## 命令权限和运行时限

默认配置允许执行任意可用命令。命令以启动进程的权限运行，可能读写文件或访问网络。保持 Gemini 的文件访问限制并只连接任务需要的文件夹。在终端直接启动此程序时，适用终端进程的权限。

配置在前缀下的 `etc/xlmini-task-mcp.json`。如只需固定命令，可把 `shell.allowedCommands` 改为具体可执行文件的列表，例如 `["/usr/bin/cksum", "/bin/pwd"]`。默认关闭调用方环境变量覆盖以及独立的文件读写工具。每次执行默认超时为 15 分钟，可显式请求最长 60 分钟。Gemini 或操作系统也可能提前取消调用。命令输出上限为 1 MiB。

例如，把 `shell.exec` 的 `timeoutMs` 设为 `1800000`，会给该命令 30 分钟的服务端时限。使用独立 MCP 客户端时，也要相应延长客户端的请求超时。

在 Gemini Mac App 1.150.3.1601 的原生 Task 中，`/bin/sleep 125` 返回了 `CLIENT_TIMEOUT`。通过独立 stdio 客户端调用同一服务和命令，耗时约 125 秒，退出码为 0。调大服务端时限无法保证 Gemini 会等到结果。命令有副作用时，遇到客户端超时请先检查执行结果再决定是否重试。

该版本的本地 `shell.exec` 确认框只显示 **Cancel** 和 **Allow**，本机连接器详情也未显示 **Always allow**。要减少连续操作的确认次数，可以把相关步骤写进一个经过检查的项目脚本，再让 Gemini 调用一次。

更新时执行 `git pull --ff-only` 后重新运行 `./install.sh`，再重新连接 Gemini。已有配置会保留。旧安装若需采用新时限，请在配置的 `shell` 对象中设置 `defaultRuntimeMs` 为 `900000`、`maxRuntimeMs` 为 `3600000`。要停用，先在 Gemini 断开连接。要卸载，删除安装前缀下的 `bin/xlmini-task-mcp` 和 `share/xlmini-task-mcp`；配置文件可单独保留。

## 来源与复现

仓库直接分发 `bundle/stdio.mjs`，安装时只需 Node.js。启动器启用文本 JSON 结果，同时保留 MCP 结构化结果。实现来自 [chatgpt-open-remote-mcp 的固定提交](https://github.com/luxiaolei/chatgpt-open-remote-mcp/tree/04e4aad2505120250b6c7ce8a059db15e786850c)。

维护者可使用 Node.js 22.13 或更高版本、pnpm 11.20.0 和 Git 运行 `./scripts/rebuild.sh`。脚本在临时目录检出固定提交，按上游锁文件安装依赖，用 esbuild 0.28.2 打包，并与仓库文件逐字节比较。许可证见 [LICENSE](LICENSE) 和 [第三方声明](THIRD-PARTY-NOTICES.md)。
