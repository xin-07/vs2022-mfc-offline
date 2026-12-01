# VS2022 MFC 离线安装包

Visual Studio 2022 **C++ MFC 组件（ATLMFC）** 完整离线安装布局，用于给**无网络**的电脑补装 MFC。

- 渠道：VS2022 Current（17.14.37906.3）
- 组件：`Microsoft.VisualStudio.Component.VC.ATLMFC`（含 x86/x64 MFC 库、MBCS、头文件、源码、ATL、再发行包）
- 布局体积：约 1.74 GB，540 个文件
- 所有文件均 ≤ 90 MB（超过的已切分为 `.001` / `.002` 分卷，以通过 GitHub 100MB 单文件限制）

## 目标电脑上的使用步骤

### 1. 获取本仓库

在有网络的中转电脑上克隆本仓库，再拷贝到无网络电脑（U盘/内网共享均可）：

```bash
git clone https://github.com/<你的用户名>/vs2022-mfc-offline.git
```

### 2. 合并分卷（必须先做）

双击运行布局根目录的：

```
join-parts.cmd
```

它会把所有 `*.001`、`*.002` 文件合并回原始文件并删除分卷。完成后布局即为完整的微软官方离线布局。

> 可选校验：`powershell -Command "Get-FileHash <文件> -Algorithm SHA256"` 对照 `SHA256SUMS.txt`

### 3. 离线安装 MFC

布局根目录带齐了 4 个版本的引导程序，按目标电脑已装的 VS2022 版本选择其一运行（命令行或双击均可，双击进图形界面后勾选 MFC 组件即可）：

| 目标机已装 | 运行 |
|---|---|
| VS2022 Community | `vs_community.exe` |
| VS2022 Professional | `vs_professional.exe` |
| VS2022 Enterprise | `vs_enterprise.exe` |
| VS2022 Build Tools | `vs_buildtools.exe` |

静默安装示例（管理员命令行，指向已有的 VS 安装路径）：

```bat
vs_community.exe --quiet --wait --norestart --installPath "C:\Program Files\Microsoft Visual Studio\2022\Community"
```

或交互式：直接双击对应 `vs_*.exe`，安装器会**优先使用本地布局**（离线），在“修改”界面勾选 **“C++ MFC for latest v143 build tools”** 完成安装。

> 提示：若安装器仍尝试联网，说明布局不完整——先确认第 2 步分卷全部合并成功。

## 仓库说明

本仓库仅用于文件传输，内容全部来自微软官方公开分发的安装包，无任何修改。

- `SHA256SUMS.txt`：全部文件的 SHA256 校验清单
- `join-parts.cmd` / `join-parts.ps1`：分卷合并脚本
- `vs_*.exe`：各版本 VS2022 引导程序（官方原版）
- 其余目录/文件：微软离线布局原样内容
