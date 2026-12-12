<div align="center">

# 📦 openwrt-package-HiH

[![CI](https://github.com/H-i-H/openwrt-package-HiH/actions/workflows/build.yml/badge.svg)](https://github.com/H-i-H/openwrt-package-HiH/actions)
![Platform](https://img.shields.io/badge/platform-x86__64%20%7C%20R4S%20%7C%20Pi4-blue)
![OpenWrt](https://img.shields.io/badge/OpenWrt-25.12.x-brightgreen)
![License](https://img.shields.io/badge/license-GPL--3.0-orange)

**自用 OpenWrt 25.12 软件包源 —— 签名 APK 仓库 + 编译 Feed 双模**

一个仓库，两种用法：**设备直装**（签名源，`apk add` 即装）与 **编译集成**（`src-git` 一行接入固件）

</div>

---

## ✨ 简介

| | |
|---|---|
| 🔏 **签名软件源** | GitHub Pages 托管，EC 公钥验签，免 `--allow-untrusted` 直装 |
| 🔧 **编译 Feed** | 标准 OpenWrt 布局，一行 `src-git` 接入固件 |
| 🤖 **自动化** | 每周上游同步 + CI 三平台编译签名发布 |
| 🔄 **持续更新** | 每次同步拉取上游最新版本，同步成功后刷新版本记录，Feed 始终可用 |

### 🎯 拿来即用（编进固件）

在 buildroot 中接入本 feed 后，再勾选 `CONFIG_PACKAGE_hih-repo=y`，
固件首次启动会自动写入正确的软件源地址和签名公钥，无需手动配置。

<details>
<summary>📂 仓库结构（点击展开）</summary>

```
├── .github/workflows/
│   ├── build.yml              # 编译·签名·发布（PR 单平台验证 / main 三平台发布）
│   └── sync.yml               # 每周上游同步 → 自动开 PR
├── build/
│   └── packages.list          # 晋级清单：本地测过的包才进 CI 发布
├── scripts/
│   ├── sync.sh                # 上游同步（递归找 Makefile + 版本记录）
│   ├── build.sh               # 统一编译脚本（本地与 CI 共用）
│   └── repo.sh                # 签名 + 组装 APK 软件源
├── appfilter/                 # 应用过滤守护进程
├── cups/                      # CUPS 打印服务（mini/bsd/client/full 四变体）
├── dae/                       # dae 代理核心
├── ddns-go/                   # 动态域名解析
├── hih-repo/                  # 软件源配置包
├── honk/                      # eBPF 透明代理核心
├── luci-app-cups/             # CUPS 管理界面
├── luci-app-dae/              # dae 代理界面
├── luci-app-ddns-go/          # DDNS-GO 界面
├── luci-app-honk/             # Doona 面板
├── luci-app-oaf/              # 应用过滤界面
├── luci-app-passwall/         # PassWall 代理前端
├── luci-app-quickfile/        # 文件管理器界面
├── luci-app-rustdesk-hih/     # RustDesk 管理界面
├── luci-app-shadow-tls/       # Shadow-TLS 界面
├── luci-app-socat/            # 端口转发界面
├── luci-app-tcp-bbr/          # TCP 拥塞控制界面
├── luci-app-vlmcsd/           # VLMCSD 界面
├── luci-lib-daeuniverse/      # dae 通用组件
├── luci-theme-7dollar/        # 自定义主题
├── oaf/                       # 应用过滤内核模块（源码）
├── quickfile/                 # 文件管理器后端
├── rustdesk-server/           # RustDesk 服务端
├── shadow-tls/                # Shadow-TLS 代理
├── smartdns/                  # 智能 DNS
├── tcp-bbr/                   # BBR 加速
├── v2ray-geodata/             # GeoIP/GeoSite 数据
├── vlmcsd/                    # KMS 服务
├── vmlinux-btf/               # BTF 调试信息
├── vmlinux-btf-builtin/       # BTF 调试信息（内嵌版）
├── Xray-core/                 # Xray 代理核心
├── hih.pem                    # 软件源签名公钥
├── NOTES.md                   # 全量踩坑笔记（症状→原因→解法）
└── upstreams.lock             # 上游版本记录（每次同步自动刷新）
```

</details>

---

## 🖥️ 支持的目标平台

| 设备 | SDK target | 包架构 | 验证状态 |
| :---: | :---: | :---: | :---: |
| 🖥️ x86\_64 软路由 / 虚拟机 | `x86/64` | `x86_64` | ✅ 编译 + 虚拟机实测 |
| 📡 NanoPi R4S | `rockchip/armv8` | `aarch64_generic` | ✅ 编译 + 真机实测 |
| 🍓 树莓派 4 | `bcm27xx/bcm2711` | `aarch64_cortex-a72` | ✅ 云端编译 |

---

## 📋 软件包清单

> 全部包均适用于以上 3 个平台。标注 **(noarch)** 的为架构无关包。

<details>
<summary>🖥️ <b>LuCI 界面</b>（noarch，14 个）</summary>

| 包名 | 说明 | 依赖 |
|---|---|---|
| `luci-app-tcp-bbr` | 🚀 TCP 拥塞控制（BBR / cubic / reno） | tcp-bbr |
| `luci-app-cups` | 🖨️ CUPS 打印服务管理 | cups-full |
| `luci-app-ddns-go` | 🌐 DDNS-GO 动态域名 | ddns-go |
| `luci-app-rustdesk-hih` | 🖥️ RustDesk 远程桌面 | rustdesk-server |
| `luci-app-vlmcsd` | 🔑 VLMCSD KMS 激活服务 | vlmcsd |
| `luci-app-shadow-tls` | 🔒 Shadow-TLS 代理 | shadow-tls |
| `luci-app-socat` | 🔌 端口转发管理 | socat |
| `luci-app-oaf` | 🛡️ 应用过滤界面 | appfilter + kmod-oaf |
| `luci-app-passwall` | 🧭 代理工具前端 | xray-core 等 |
| `luci-app-quickfile` | 📁 文件管理器界面 | quickfile |
| `luci-app-honk` | ⚡ eBPF 透明代理面板 | honk |
| `luci-app-dae` | 🔗 dae 代理界面 | dae |
| `luci-theme-7dollar` | 🎨 自定义 LuCI 主题 | — |
| `luci-lib-daeuniverse` | 📚 dae 通用组件 | — |

</details>

<details>
<summary>⚙️ <b>服务与工具</b>（11 个）</summary>

| 包名 | 说明 |
|---|---|
| `cups-full` | 🖨️ CUPS 打印服务全功能版（含 Web 管理 + 中文界面） |
| `ddns-go` | 🌐 动态域名解析 |
| `quickfile` | 📁 文件管理器后端 |
| `rustdesk-server` | 🖥️ RustDesk 远程桌面服务端 |
| `vlmcsd` | 🔑 KMS 激活服务 |
| `shadow-tls` | 🔒 Shadow-TLS 代理 |
| `tcp-bbr` | 🚀 BBR 加速模块 |
| `honk` | ⚡ eBPF 透明代理核心（64 位，需 BTF） |
| `dae` | 🔗 dae 代理核心 |
| `smartdns` | 🧠 智能 DNS 解析 |
| `hih-repo` | 📦 本仓库软件源配置 |

</details>

<details>
<summary>🌐 <b>代理内核</b>（14 个）</summary>

| 包名 | 说明 |
|---|---|
| `xray-core` | 🔷 Xray 代理核心 |
| `sing-box` | 📦 sing-box 代理核心 |
| `hysteria` | 🌊 Hysteria 代理 |
| `naiveproxy` | 🕵️ NaiveProxy |
| `shadowsocks-rust` | 🦀 SS-Rust |
| `shadowsocksr-libev` | 🔐 SSR |
| `simple-obfs` | 🌫️ simple-obfs 混淆 |
| `microsocks` | 🧦 轻量 SOCKS5 |
| `ipt2socks` | 🔀 iptables 转 SOCKS |
| `dns2socks` | 🔁 DNS 转 SOCKS |
| `chinadns-ng` | 🇨🇳 中国 DNS 分流 |
| `geoview` | 🌍 GeoIP/GeoSite 工具 |
| `v2ray-geodata` | 🗺️ GeoIP/GeoSite 数据 |
| `tcping` | 📡 TCP 端口检测 |

</details>

<details>
<summary>🧩 <b>内核模块与 BTF</b>（4 个）</summary>

| 包名 | 说明 |
|---|---|
| `appfilter` | 🛡️ 应用过滤守护进程 |
| `kmod-oaf` | ⚙️ 应用过滤内核模块（内核 6.12.112） |
| `vmlinux-btf` | 🔬 BTF 调试信息（外部加载） |
| `vmlinux-btf-builtin` | 🔬 BTF 调试信息（内核自带） |

> `vmlinux-btf` 与 `vmlinux-btf-builtin` 互斥，按内核二选一：
> 官方内核（无内嵌 BTF）→ `vmlinux-btf`；内核自带 BTF（如 ImmortalWrt）→ `vmlinux-btf-builtin`。

</details>

---

## 🚀 快速开始

### 📱 用法 A · 设备直装（签名源）

<details>
<summary>在路由器上执行一次（OpenWrt 25.12.x）</summary>

```
mkdir -p /etc/apk/keys /etc/apk/repositories.d
wget -O /etc/apk/keys/hih.pem https://h-i-h.github.io/openwrt-package-HiH/hih.pem
. /etc/openwrt_release
echo "https://h-i-h.github.io/openwrt-package-HiH/25.12.6/${DISTRIB_ARCH}/packages.adb" \
  > /etc/apk/repositories.d/hih.list
apk update
```

> ⚠️ 架构名务必用 `${DISTRIB_ARCH}`，不要用 `$(apk --print-arch)`（两者不同，详见 NOTES 7.2）。中国大陆网络若 `apk update` 报 SSL 超时，将官方源换为国内镜像（见 NOTES 2.3）。

</details>

<details>
<summary>按需安装软件包</summary>

```
# 🎨 主题
apk add luci-theme-7dollar

# 🔌 端口转发管理（自动带入 socat 本体）
apk add luci-app-socat

# 📁 文件管理器（主程序 + Web 界面）
apk add quickfile luci-app-quickfile

# 🧭 代理（前端 + 核心；chinadns-ng、v2ray-geoip 等依赖自动拉取）
apk add luci-app-passwall xray-core

# 🛡️ 应用过滤（守护进程 + 内核模块 + 界面）
apk add appfilter kmod-oaf luci-app-oaf

# ⚡ eBPF 透明代理 + Doona 面板（vmlinux-btf 自动带入，仅 64 位）
apk add honk luci-app-honk luci-lib-daeuniverse

# 🖨️ CUPS 打印服务
apk add cups-full luci-app-cups

# 🚀 TCP 加速（BBR 切换界面）
apk add tcp-bbr luci-app-tcp-bbr

# 🌏 中文语言包（按需）
apk add luci-i18n-socat-zh-cn luci-i18n-quickfile-zh-cn \
        luci-i18n-oaf-zh-cn luci-i18n-passwall-zh-cn
```

</details>

### 🔧 用法 B · 编译固件时作为 Feed

<details>
<summary>一键添加到固件源码（自动去重）</summary>

```
grep -q 'openwrt-package-HiH' feeds.conf.default || \
  echo "src-git HiH https://github.com/H-i-H/openwrt-package-HiH.git" >> feeds.conf.default
```

然后：

```
./scripts/feeds update -a
./scripts/feeds install -a -p HiH
make menuconfig    # LuCI → Applications / Themes 中勾选所需包
```

</details>

### 🛠️ 二次打包 / 自建签名源

<details>
<summary>完整工具链脚本，可复刻签名发布流程</summary>

```
bash scripts/build.sh <target>              # 按 build/packages.list 编译（本地/CI 同款）
APK_SIGN_KEY=<私钥> bash scripts/repo.sh    # 签名并组装软件源（repo/ 目录）
```

</details>

---

## ⚠️ 版本要求

| 项目 | 要求 |
|---|---|
| 💿 固件 | OpenWrt / ImmortalWrt **25.12.x**（apk 包管理；24.10 及以前为 ipk，不适用） |
| 🧩 内核 | kmod-oaf、vmlinux-btf 锁定 **6.12.112**（官方 25.12.6）；换内核需重编 |
| ⚡ honk | 仅 64 位；需 25.12 系内核 + BTF；kmod-veth、kmod-sched-bpf 等依赖自动拉取 |

> 💡 honk 装好后，Doona 面板默认监听 `http://<路由器IP>:9527`，首次打开按提示创建用户。

---

## 🔄 同步与更新机制

本仓库通过 `scripts/sync.sh` 从上游自动同步，**始终拉取最新可用版本**：

| 步骤 | 说明 |
|:---:|---|
| 1️⃣ **拉取** | 每周自动（或手动触发）从上游仓库拉取最新代码 |
| 2️⃣ **验证** | 同步的包经过 CI 三平台编译验证，确保可用 |
| 3️⃣ **记录** | 同步成功后刷新 `upstreams.lock`，记录当前各包的版本快照 |
| 4️⃣ **发布** | 编译签名后发布到软件源 |

> 📌 `upstreams.lock` 是**版本记录**而非版本限制——每次同步自动更新为最新版本，方便追溯和复现。使用 Feed 的用户始终拿到经过验证的可用版本。

---

## 🔧 维护

| 操作 | 方法 |
|---|---|
| 🔄 **上游更新** | 每周一凌晨自动同步并开 PR，CI 绿后自动合并发布；也可手动 `bash scripts/sync.sh` |
| ➕ **加新包** | 本地编译 + 真机验收通过 → 在 `build/packages.list` 加一行 → push |
| 🐛 **排错** | 一切报错先查 [NOTES.md](NOTES.md) |

---

## ⭐ 致谢

itsmaiGe · chenmozhijin · sbwml · destan19 · jackadam1981 · jeessy2 · Openwrt-Passwall · XTLS · RustDesk · daeuniverse · QiuSimons 及 OpenWrt 官方项目。

## 📄 License

各软件包遵循其上游许可证（多为 GPL-3.0）；仓库脚本与文档随仓库同权。