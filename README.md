# codex-windows

适用于 Windows 10 / 11 的 Codex 桌面背景主题启动器。

它通过一次性的本机调试连接，为当前启动的 Codex 应用动漫背景；不会修改 Codex 的签名安装文件，也不会永久替换系统中的默认界面。

![Codex 动漫背景效果预览](codex-anime-theme-preview.png)

## 快速使用

1. 下载或克隆本仓库，并保留目录中的全部文件。
2. 完全退出 Codex，确认后台没有残留的 `ChatGPT.exe` 或 `Codex` 进程。
3. 双击 `START-WINDOWS.bat`。
4. 等待启动器自动查找 Codex、选择兼容的 Node.js 运行时并应用背景。

想恢复默认背景时，完全退出 Codex，再使用开始菜单、桌面或任务栏中的原 Codex 图标正常启动即可。

## Windows 兼容处理

启动器会自动处理不同 Codex 版本之间的目录变化：

- 自动识别 Microsoft Store / Appx 版 Codex 的应用身份。
- 通过 Windows Appx 启动接口打开受保护的 Store 应用，不直接运行 `WindowsApps` 中的程序文件。
- 自动扫描 `%LOCALAPPDATA%\OpenAI\Codex\runtimes\cua_node` 下带版本编号的 Node.js 运行时。
- 兼容旧版 `%LOCALAPPDATA%\OpenAI\Codex\bin\node.exe`。
- 可以使用系统 `PATH` 中功能完整的 Node.js。
- 找到 Node.js 后会实际验证 `fetch` 与 `WebSocket`，自动跳过不兼容的旧版本。

非标准安装位置可以通过 `CODEX_EXE` 和 `CODEX_THEME_NODE` 手动指定，详细命令见 `README-WINDOWS-详细说明.md`。

## 更换背景图片

将自己的 PNG 图片重命名为：

```text
codex-anime-background.png
```

替换仓库中的同名文件，然后完全退出 Codex并重新运行 `START-WINDOWS.bat`。

`codex-anime-theme-preview.png` 只用于文档预览，不是启动器实际读取的背景文件。

## 文件说明

| 文件 | 用途 |
| --- | --- |
| `START-WINDOWS.bat` | Windows 用户双击使用的主入口 |
| `Start-Codex-Anime-Theme-Windows.ps1` | 检测运行环境、启动 Codex 并调用注入程序 |
| `inject-theme.js` | 向当前 Codex 页面应用背景和透明样式 |
| `codex-anime-background.png` | 实际背景图片 |
| `codex-anime-theme-preview.png` | GitHub 文档效果预览图 |
| `README-WINDOWS-详细说明.md` | 完整使用方法、故障排查和高级设置 |

## 安全说明

主题运行时会临时打开 Chromium/Electron 的本机调试端口，默认端口为 `9223`。连接使用 `127.0.0.1`，不会主动向局域网开放，但同一台电脑上以当前用户身份运行的其他软件可能访问该端口。

处理敏感任务时，建议完全退出主题版 Codex，并使用系统原来的 Codex 图标正常启动。

本项目是非官方的可逆运行时主题，与 OpenAI 没有隶属或背书关系。
