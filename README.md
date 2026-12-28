# Dotfiles

个人开发环境配置文件，使用 [GNU Stow](https://www.gnu.org/software/stow/) 进行模块化管理。

## 模块说明

| 模块 | 说明 | 目标路径 |
| :--- | :--- | :--- |
| `nvim` | Neovim 配置（基于 `lazy.nvim`） | `~/.config/nvim` |
| `tmux` | Tmux 配置 | `~/.tmux.conf` |
| `clangd` | Clangd C/C++ LSP 配置 | `~/.config/clangd` |
| `vim` | Vim9 配置（详见 [README_vim.md](./README_vim.md)） | `~/.config/vim` |
| `helix` | Helix 编辑器配置 | `~/.config/helix` |
| `personal` | Shell 别名/环境变量与 macOS Karabiner 键位配置 | 手动引入 |

## 快速开始

### 1. 克隆仓库到 Home 目录

```bash
git clone <repo-url> ~/dotfiles
cd ~/dotfiles
```

### 2. 安装 GNU Stow

```bash
# macOS
brew install stow

# CentOS / RHEL
sudo yum install stow

# Ubuntu / Debian
sudo apt install stow
```

### 3. 安装 / 卸载模块

在 `~/dotfiles` 目录下执行：

```bash
# 安装单个或多个模块（可选：nvim tmux clangd vim helix）
stow nvim tmux clangd

# 卸载模块
stow -D nvim
```

### 4. 加载个人 Shell 配置

在 `~/.zshrc` 中添加：

```bash
source ~/dotfiles/personal/.personalrc
```

## 模块依赖与配置

### Neovim (`nvim`)

**依赖：**
- **Neovim**（必需）：低版本 Linux 可从 [neovim-releases](https://github.com/neovim/neovim-releases/releases) 下载预编译二进制，或参考文末从源码编译。
- **ripgrep**（必需）：用于全局搜索。
- **Node.js**（推荐）：部分插件与 LSP 依赖。
- **bat**（可选）：文件预览高亮。
- **LSP**（可选）：按需安装语言服务器，例如 Go：
  ```bash
  go install golang.org/x/tools/gopls@latest
  ```

> 插件管理器 `lazy.nvim` 会在首次启动 Neovim 时自动安装。

**环境变量（`NVIM_JSON_CONF`）：**

可通过 `NVIM_JSON_CONF` 覆盖 `nvim/.config/nvim/lua/yc/vim/env.lua` 中的默认开关（均为 `true`）：

```bash
export NVIM_JSON_CONF='{
  "treesitter_textobj": true,
  "semantic_token": true,
  "winbar": true,
  "inlayhint": true,
  "usePlaceholders": true
}'
```

### Tmux (`tmux`)

- **tmux**（必需，建议尽量使用高版本）

### Clangd (`clangd`)

- **clangd**（必需）

### Vim (`vim`)

详见 [README_vim.md](./README_vim.md)。

---

## 附录：从源码编译

<details>
<summary>从源码编译 Neovim</summary>

```bash
git clone https://github.com/neovim/neovim -b <latest-release-branch>
cd neovim

# 系统目录安装
make CMAKE_BUILD_TYPE=Release CMAKE_INSTALL_PREFIX=/usr/local/nvim -j$(nproc)
make install

# 或安装到用户目录（老版本 Linux 可能需要附加 DEPS_CMAKE_FLAGS）
# make CMAKE_BUILD_TYPE=Release CMAKE_INSTALL_PREFIX=~/local/bin/nvim \
#   DEPS_CMAKE_FLAGS=-DTREESITTER_ARGS=-DCMAKE_C_FLAGS=-D_BSD_SOURCE -j30
# make install
```

配置 `PATH` 并验证：

```bash
export PATH="/usr/local/nvim/bin:${PATH}"
```

在 Neovim 中执行 `:version`，确认 `Build type: Release`。

</details>

<details>
<summary>从源码编译 Clang / Clangd / LLDB</summary>

```bash
git clone https://github.com/llvm/llvm-project
cd llvm-project

cmake -S llvm -B build -G "Unix Makefiles" \
  -DLLVM_ENABLE_PROJECTS="clang;lldb;clang-tools-extra" \
  -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_INSTALL_PREFIX=/usr/local/llvm

cmake --build build -j16
cd build && make install
```

</details>
