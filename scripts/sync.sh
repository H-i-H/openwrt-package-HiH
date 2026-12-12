#!/usr/bin/env bash
# scripts/sync.sh —— 一键同步所有上游包到本仓库
# 用法：bash scripts/sync.sh
set -euo pipefail
cd "$(dirname "$0")/.."

LOCK=upstreams.lock
echo "sync $(date '+%F %T')" > $LOCK   # 每次同步清空重建，记录本次快照

# 同步单个软件包仓库（自动识别"仓库根就是包"或"包在子文件夹"两种情况）
sync_pkg() {
  local dest=$1 url=$2
  local tmp; tmp=$(mktemp -d)
  echo "==> [$dest]"
  git clone --depth 1 "$url" "$tmp/r"
  if [ -f "$tmp/r/Makefile" ]; then
    rm -rf "$dest"; mkdir -p "$dest"
    cp -r "$tmp/r"/. "$dest"/
    rm -rf "$dest/.git"
  elif [ -d "$tmp/r/$dest" ]; then
    rm -rf "$dest"; cp -r "$tmp/r/$dest" "$dest"
  else
    echo "!! $dest 结构不认识，请手动检查 $url"; exit 1
  fi
  echo "$dest $url $(git -C "$tmp/r" rev-parse HEAD)" >> $LOCK
  rm -rf "$tmp"
}

# 同步多包仓库（递归找所有含 Makefile 的目录，摊平复制过来）
sync_feed() {
  local url=$1
  local tmp; tmp=$(mktemp -d)
  echo "==> [feed] $url"
  git clone --depth 1 "$url" "$tmp/r"
  # 递归找所有含 Makefile 的目录（支持嵌套结构如 packages/print/cups/）
  while IFS= read -r mk; do
    local d; d=$(dirname "$mk")
    case "$d" in *"/.git"*) continue ;; esac
    # 只认真正的 OpenWrt 包 Makefile（有 include rules.mk 或 luci.mk）
    grep -q 'include $(TOPDIR)/rules.mk\|include $(TOPDIR)/feeds/luci/luci.mk' "$mk" 2>/dev/null || continue
    local real_pkg
    real_pkg=$(grep -oP 'PKG_NAME\s*:=\s*\K\S+' "$mk" 2>/dev/null | head -1) || true
    [ -z "$real_pkg" ] && real_pkg=$(basename "$d")
    echo "  -> $real_pkg (from ${d#$tmp/r/})"
    rm -rf "$real_pkg"
    mkdir -p "$real_pkg"
    cp -r "$d"/. "$real_pkg"/
  done < <(find "$tmp/r" -mindepth 1 -name Makefile 2>/dev/null)
  echo "feed $url $(git -C "$tmp/r" rev-parse HEAD)" >> $LOCK
  rm -rf "$tmp"
}

# ---- 自研包（无上游 Makefile，不需要同步）----
# luci-app-ddns-go / luci-app-rustdesk-hih / luci-app-vlmcsd / luci-app-shadow-tls / luci-app-cups
# ddns-go / vlmcsd / cups / rustdesk-server / tcp-bbr（Makefile 自研，源码编译时从 PKG_SOURCE_URL 自动下载）
# 注：shadow-tls 的 Makefile 来自 openwrt-passwall-packages，已被 sync_feed 覆盖

# ---- 单包仓库 ----
sync_pkg luci-theme-7dollar https://github.com/itsmaiGe/luci-theme-7dollar
sync_pkg luci-app-socat     https://github.com/chenmozhijin/luci-app-socat

# ---- 多包仓库 ----
sync_feed https://github.com/sbwml/luci-app-quickfile
sync_feed https://github.com/destan19/OpenAppFilter
sync_feed https://github.com/Openwrt-Passwall/openwrt-passwall
sync_feed https://github.com/Openwrt-Passwall/openwrt-passwall-packages
sync_feed https://github.com/jackadam1981/OpenWrt_OpenPrinting_cups
sync_feed https://github.com/daeuniverse/openwrt-packages

# ---- honk 特例：打包规则要求源码放在 honk/src ----
echo "==> [honk/src]"
tmp=$(mktemp -d)
git clone --depth 1 https://github.com/daeuniverse/honk "$tmp/r"
rm -rf honk/src; mkdir -p honk/src
cp -r "$tmp/r"/. honk/src/
rm -rf honk/src/.git
echo "honk/src https://github.com/daeuniverse/honk $(git -C "$tmp/r" rev-parse HEAD)" >> $LOCK
rm -rf "$tmp"

echo
echo "同步完成！"
echo "本次记录 $(grep -c ' ' "$LOCK") 个上游条目 → $LOCK"
cat "$LOCK"