#!/usr/bin/env bash
# 统一编译脚本：本地与 GitHub Actions 共用，保证两边行为一致
# 用法: ./scripts/build.sh <SDK-target> [编译目标...]
#   例: ./scripts/build.sh x86/64
#       ./scripts/build.sh rockchip/armv8 xray-core
set -euo pipefail
TARGET=${1:?用法: $0 <target> [编译目标...]}; shift || true
RELEASE=${RELEASE:-25.12.6}
ROOT=$(cd "$(dirname "$0")/.." && pwd)

# 没点名包就读晋级清单
if (($#)); then PKGS=("$@"); else
  mapfile -t PKGS < <(sed 's/#.*//; s/^[[:space:]]*//; s/[[:space:]]*$//' "$ROOT/build/packages.list" | grep -v '^$')
  # 包名 → 目录名映射（cups-full 是 cups/Makefile 的子包）
  declare -A PKG_DIR=(
    [cups-full]="cups"
    [cups-mini]="cups"
    [cups-bsd]="cups"
    [cups-client]="cups"
    [vmlinux-btf-builtin]="vmlinux-btf-builtin"
  )
fi

SDKDIR="$HOME/sdk/${TARGET//\//-}-sdk"    # x86/64 → ~/sdk/x86-64-sdk
mkdir -p "$HOME/sdk"

# 没有 SDK 就自动下载
if [ ! -f "$SDKDIR/feeds.conf.default" ]; then
  BASE="https://downloads.openwrt.org/releases/$RELEASE/targets/$TARGET"
  SDK=$(curl -fsSL "$BASE/" | grep -oE 'openwrt-sdk-[^"<>]*\.tar\.zst' | head -n1)
  [ -n "$SDK" ] || { echo "在 $BASE 找不到 SDK"; exit 1; }
  wget -c -q --show-progress -P "$HOME/sdk" "$BASE/$SDK"
  rm -rf "$SDKDIR"; mkdir -p "$SDKDIR"
  tar xf "$HOME/sdk/$SDK" --strip-components=1 -C "$SDKDIR"
fi

cd "$SDKDIR"
cp feeds.conf.default feeds.conf
echo "src-link HiH $ROOT" >> feeds.conf
./scripts/feeds update -a
./scripts/feeds install -f -p HiH -a

# 已知修复: Go 1.27（把 NOTES.md 第 2 条的踩坑固化成代码）
sed -i 's/GO_DEFAULT_VERSION:=1.26/GO_DEFAULT_VERSION:=1.27/' \
  feeds/packages/lang/golang/golang-values.mk
./scripts/feeds install -f golang1.27

make defconfig
make package/golang1.27/compile V=s -j"$(nproc)"   # Go 工具链

# ---- honk 特例：需要 rustup 工具链（SDK 的 lang/rust 版本不足，见 NOTES 9.1）----
if printf '%s\n' "${PKGS[@]}" | grep -qE '^(honk|luci-app-honk)$'; then
  export PATH="$HOME/.cargo/bin:$PATH"
  if ! command -v rustup >/dev/null 2>&1; then
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --default-toolchain none
    export PATH="$HOME/.cargo/bin:$PATH"
  fi
  HONK_STABLE=$(grep -oP '^channel\s*=\s*"\K[^"]+' "$ROOT/honk/src/rust-toolchain.toml" 2>/dev/null || echo stable)
  HONK_NIGHTLY=$(grep -oP '^channel\s*=\s*"\K[^"]+' "$ROOT/honk/src/crates/honk-ebpf/rust-toolchain.toml")
  case "$TARGET" in
    x86/64)          RUST_TARGET=x86_64-unknown-linux-musl ;;
    rockchip/armv8|bcm27xx/bcm2711) RUST_TARGET=aarch64-unknown-linux-musl ;;
    *)               RUST_TARGET="" ;;
  esac
  [ -n "$RUST_TARGET" ] && rustup toolchain install "$HONK_STABLE" --profile minimal --target "$RUST_TARGET"
  rustup toolchain install "$HONK_NIGHTLY" --profile minimal --component rust-src --component llvm-tools
  if ! command -v bpf-linker >/dev/null 2>&1; then
    BPFL_VER=${BPF_LINKER_VERSION:-0.13.0}
    curl -fsSL --retry 3 -o /tmp/bpf-linker.tar.zst \
      "https://github.com/aya-rs/bpf-linker/releases/download/v${BPFL_VER}/bpf-linker-x86_64-unknown-linux-musl.tar.zst"
    zstd -dc /tmp/bpf-linker.tar.zst | tar -xf - -C "$HOME/.cargo/bin"
    bpf-linker --version
  fi
  # 替换 SDK 自带的假 rustc/cargo 为 rustup shim（让 rust-toolchain.toml 管理版本）
  for fake in $(find "$SDKDIR/staging_dir" \( -name rustc -o -name cargo \) -type f 2>/dev/null | grep -v bash_completion); do
    mv "$fake" "$fake.orig" && ln -sf "$HOME/.cargo/bin/$(basename "$fake")" "$fake"
    echo "[honk] 替换 SDK 假工具链: $fake"
  done
  # 预装所有组件（防 shim 边编边装打架）
  for tc in "$HONK_STABLE" "$HONK_NIGHTLY"; do
    rustup component add rustfmt clippy rust-src llvm-tools --toolchain "$tc" 2>/dev/null || true
  done
fi

# ---- vmlinux-btf 特例：honk/dae 的依赖链会拽出它，必须带参数编译 ----
BTF_VER=${BTF_VER:-6.12.112}
BTF_TAG=${BTF_TAG:-openwrt-25.12.6-6.12.112-20261122}
T=${TARGET//\//-}                       # x86/64 → x86-64
BTF_TAR="25.12.6-vmlinux-${T}-${BTF_VER}.tar.xz"
if [ ! -f "dl/$BTF_TAR" ]; then
  wget -c -q --show-progress -P dl \
    "https://github.com/daeuniverse/openwrt-packages/releases/download/${BTF_TAG}/${BTF_TAR}" \
    || echo "警告: BTF 下载失败，可手动把 $BTF_TAR 放进 $(pwd)/dl/ 再重跑"
fi
BLOB=""
if [ -f "dl/$BTF_TAR" ]; then
  rm -rf tmp-btf && mkdir tmp-btf
  tar xf "dl/$BTF_TAR" -C tmp-btf
  for f in $(find tmp-btf -type f); do
    [ "$(od -An -tx1 -N2 "$f" | tr -d ' \n')" = "9feb" ] && { BLOB="$PWD/$f"; break; }
  done
fi

for p in "${PKGS[@]}"; do
  echo "==> 编译 $p"
  HONK_ENV=""
  case "$p" in honk|luci-app-honk)
    HONK_ENV="RUSTC=$HOME/.cargo/bin/rustc CARGO=$HOME/.cargo/bin/cargo"
  esac
  if [ -n "$BLOB" ]; then
    pdir="${PKG_DIR[$p]:-$p}"
    make "package/$pdir/compile" V=s -j"$(nproc)" \
      VMLINUX_BTF_SRC="$BLOB" VMLINUX_BTF_VERSION="$BTF_VER" $HONK_ENV
  else
    make "package/$pdir/compile" V=s -j"$(nproc)" $HONK_ENV
  fi
done

# 收集产物：本 feed 的包 + 内核模块 → dist/<架构>/
ARCH=$(find bin/packages -maxdepth 1 -mindepth 1 -type d -printf '%f\n' | head -1)
DEST="$ROOT/dist/$ARCH"; mkdir -p "$DEST"
find "bin/packages/$ARCH/HiH" -name '*.apk' -exec cp {} "$DEST/" \;
# 复制 SDK 的 apk 工具链到 dist/（保持 ../lib 相对路径）
HOST="$SDKDIR/staging_dir/host"
if [ -x "$HOST/bin/apk" ]; then
    mkdir -p "$DEST/apk-tool/bin" "$DEST/apk-tool/lib"
    cp "$HOST/bin/apk" "$HOST/bin/.apk.bin" "$DEST/apk-tool/bin/"
    cp -a "$HOST/lib/"*.so* "$DEST/apk-tool/lib/" 2>/dev/null
    cp -a "$HOST/lib/ld-linux"* "$DEST/apk-tool/lib/" 2>/dev/null
    printf '#!/bin/sh\nexec "$(dirname "$0")/apk-tool/bin/apk" "$@"\n' > "$DEST/apk-bin"
    chmod +x "$DEST/apk-bin"
    "$DEST/apk-bin" --version 2>&1 | head -1
fi
find bin/targets -name 'kmod-oaf-*.apk' -exec cp {} "$DEST/" \;   # 只收本仓库的内核模块
echo "==> 产物收集完毕: $DEST"
ls "$DEST"
