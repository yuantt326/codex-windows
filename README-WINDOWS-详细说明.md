# Codex 动漫背景主题（Windows 专用版）

> 系统标识：**Windows 版**  
> 主启动文件：`START-WINDOWS.bat`  
> 不适用于：macOS、Linux

![Codex 动漫背景效果预览](codex-anime-theme-preview.png)

## 使用前确认

1. 电脑系统是 Windows 10 或 Windows 11。
2. 建议安装 Microsoft Store / Appx 形式的 Codex 桌面应用；其他安装方式可以通过 `CODEX_EXE` 指定程序位置。
3. 启动前必须完全退出 Codex；只关闭窗口可能不够，还要确认它没有在后台运行。
4. 本文件夹中的文件必须放在一起，不要单独移动 `.bat`、`.ps1`、图片或 `inject-theme.js`。
5. Windows 版通常不需要另外安装 Node.js。启动程序会自动寻找新版或旧版 Codex 自带的兼容运行环境；只有完全找不到时才需要安装 Node.js 22 或更高版本。

## 最简单的启动方法

1. 完全关闭 Codex。
2. 双击 `START-WINDOWS.bat`。
3. 等待 Codex 窗口打开并显示动漫背景。
4. 启动成功后，黑色命令窗口会自动关闭；Codex 可以正常继续使用。

如果启动失败，黑色窗口会停留并显示错误。请先看本页“常见问题”部分，再按任意键关闭窗口。

## 每个文件是做什么的

| 文件 | 用途 | 是否可以删除 |
| --- | --- | --- |
| `START-WINDOWS.bat` | Windows 主入口，平时只需要双击它 | 不可以 |
| `Start-Codex-Anime-Theme-Windows.ps1` | 查找 Codex、启动调试端口并调用主题程序 | 不可以 |
| `inject-theme.js` | 将图片和透明背景样式注入当前 Codex 会话 | 不可以 |
| `codex-anime-background.png` | 实际显示的背景图 | 不可以，但可以替换 |
| `codex-anime-theme-preview.png` | 说明文档中的预览图 | 可以，但建议保留 |
| `README-WINDOWS-详细说明.md` | 当前使用说明 | 建议保留 |

## 它具体做了什么

Windows 启动程序会完成以下操作：

1. 检查 Codex 是否已经在运行。
2. 在系统应用包中查找 `OpenAI.Codex` 及其应用身份。
3. 通过 Windows 的 Appx 应用启动接口打开 Store 版 Codex，并启用本机端口 `9223` 的调试连接。不会直接执行受保护的 `WindowsApps` 文件。
4. 自动寻找具备 `fetch` 和 `WebSocket` 功能的 Node.js，再运行 `inject-theme.js`。
5. 把 `codex-anime-background.png` 作为当前会话的背景。

它不会修改 Codex 的签名安装文件，也不会把主题永久写入系统。

## 恢复 Codex 默认背景

1. 完全关闭当前 Codex。
2. 不要运行本文件夹里的 `START-WINDOWS.bat`。
3. 直接点击开始菜单、桌面或任务栏中原来的 Codex 图标。

这样启动的就是默认界面，不需要卸载或删除任何内容。

## 换成自己的背景图片

1. 准备一张 PNG 图片，横屏比例的图片效果通常更好。
2. 把图片文件名改成 `codex-anime-background.png`。
3. 替换本文件夹中的同名文件。
4. 完全关闭 Codex，再双击 `START-WINDOWS.bat`。

不要把预览图 `codex-anime-theme-preview.png` 当作实际背景文件；真正使用的是 `codex-anime-background.png`。

## 常见问题

### 1. 提示 Codex 已经在运行

关闭 Codex 的全部窗口，并在任务管理器中确认没有 `Codex` 或 `ChatGPT` 相关进程。确认完全退出后，再双击启动文件。

### 2. 提示找不到已安装的 Codex

这个 Windows 版本按 Microsoft Store / Appx 安装方式查找 `OpenAI.Codex`。请先确认 Codex 桌面应用已经正确安装，并且当前 Windows 用户可以正常从开始菜单启动它。

### 3. 提示 `Start-Process` 或 `ChatGPT.exe` 拒绝访问

这表示仍在使用旧版启动文件。Microsoft Store 版 Codex 位于受保护的 `WindowsApps` 中，不能直接运行其中的 `ChatGPT.exe`。新版脚本已经改为通过 Appx 应用身份启动，请重新解压最新的 Windows 压缩包，不要继续使用旧目录里的 `.ps1`。

### 4. 提示找不到 Node 运行环境

Windows 启动程序不会再依赖某个固定的版本编号，而是按顺序自动检查：

1. `CODEX_THEME_NODE` 手动指定的路径。
2. 新版 Codex 的 `%LOCALAPPDATA%\OpenAI\Codex\runtimes\cua_node\*\bin\node.exe`。
3. 旧版 Codex 的 `%LOCALAPPDATA%\OpenAI\Codex\bin\node.exe`。
4. Windows 环境变量 `PATH` 中的 `node.exe`。
5. Codex 应用安装包内的运行环境。

找到文件后还会实际检查 `fetch` 和 `WebSocket`，功能不完整的旧版 Node.js 会自动跳过。若全部检查失败，请先正常启动或更新一次 Codex；仍然失败时，再安装 Node.js 22 或更高版本。

### 5. Codex 打开了，但没有背景

- 完全关闭 Codex后重试，尤其要清理后台残留进程。
- 确认 `inject-theme.js` 和 `codex-anime-background.png` 仍与启动文件在同一目录。
- 确认端口 `9223` 没有被其他程序占用。
- 如果刚更新过 Codex，可能是内部界面发生变化，需要后续适配主题样式。

### 6. Windows 提示脚本执行受限制

请从 `START-WINDOWS.bat` 进入，不要直接双击 `.ps1`。批处理只为本次启动临时使用 `ExecutionPolicy Bypass`，不会永久修改系统的 PowerShell 执行策略。

## 高级设置：更换调试端口

只有端口 `9223` 被占用时才需要修改。在命令提示符中进入本目录后运行：

```bat
set CODEX_THEME_PORT=9333
START-WINDOWS.bat
```

端口必须是 `1` 到 `65535` 之间的数字。关闭这个命令提示符后，临时设置会失效。

## 高级设置：手动指定程序路径

正常情况下不需要设置。只有自动检测失败，或使用非标准安装位置时才使用。

手动指定 Node.js：

```bat
set "CODEX_THEME_NODE=C:\Program Files\nodejs\node.exe"
START-WINDOWS.bat
```

手动指定 Codex 桌面程序：

```bat
set "CODEX_EXE=D:\实际目录\ChatGPT.exe"
START-WINDOWS.bat
```

这些变量只在当前命令提示符窗口中生效，不会永久修改系统配置。

## 安全说明

主题运行时会临时开放 Chromium/Electron 的本机调试端口。该连接使用 `127.0.0.1`，不会主动向局域网开放，但同一台电脑上以当前用户身份运行的其他软件可能访问它。处理敏感任务时，请关闭主题版 Codex，并用系统原来的 Codex 图标正常启动。

Codex 退出后，调试端口也会随应用关闭。此主题为非官方工具，与 OpenAI 没有隶属或背书关系。
