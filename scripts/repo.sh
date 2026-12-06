#!/bin/bash
# 组装并签名 apk 软件源
# 用法: APK_SIGN_KEY=私钥路径 ./scripts/repo.sh
# 产物: repo/<版本>/<架构>/packages.adb + *.apk，以及 repo/hih.pem

set +e
KEY="${APK_SIGN_KEY:?请设置环境变量 APK_SIGN_KEY 指向签名私钥}"

# 多级搜索 apk 工具
APK="${APK_TOOL:-}"
if [ -z "$APK" ] && [ -x "dist/apk-bin" ]; then
    APK="$(pwd)/dist/apk-bin"
fi
if [ -z "$APK" ]; then
    APK=$(find "$HOME/sdk" . -name apk -path '*/host/bin/*' -not -path '*/build_dir/*' 2>/dev/null | head -1)
fi
if [ -z "$APK" ]; then
    APK=$(command -v apk 2>/dev/null)
fi
if [ -z "$APK" ] || [ ! -x "$APK" ]; then
    echo "ERROR: 找不到 apk 工具"
    echo "  dist/apk-bin: $(ls dist/apk-bin 2>/dev/null || echo 无)"
    echo "  sdk 搜索: $(find "$HOME/sdk" . -name apk -path '*/host/bin/*' 2>/dev/null | head -1 || echo 无)"
    echo "  PATH: $(command -v apk 2>/dev/null || echo 无)"
    exit 1
fi
# 验证 apk 真的能跑（空文件返回 0 是假阳性！）
"$APK" --version >/dev/null 2>&1
rc=$?
echo "使用 apk 工具: $APK (test rc=$rc)"
if [ "$rc" -ne 0 ]; then
    echo "ERROR: apk 无法运行（rc=$rc）"
    exit 1
fi

# 从 dist/ 收集 .apk 文件并组装签名
VERSION="${RELEASE:-0.0.0}"
OUT="repo/$VERSION"
mkdir -p "$OUT"

found=0
for dir in dist dist-*; do
    [ -d "$dir" ] || continue
    for f in "$dir"/*.apk; do
        [ -f "$f" ] || continue
        cp "$f" "$OUT/"
        found=$((found + 1))
    done
done

echo "收集到 $found 个 .apk 文件"
[ "$found" -eq 0 ] && { echo "ERROR: 没有 .apk 文件"; exit 1; }

# 导出公钥
if [ -f "${KEY}.pub" ]; then
    cp "${KEY}.pub" repo/hih.pem
fi

# 签名并生成索引
(cd "$OUT" && "$APK" mkndx --root . --keys-dir . \
    --sign "$KEY" --allow-untrusted --output packages.adb ./*.apk) || {
    echo "ERROR: apk mkndx 失败"
    exit 1
}

echo "软件源组装完成: $OUT/packages.adb"
