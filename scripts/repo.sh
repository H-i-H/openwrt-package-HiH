#!/bin/bash
# 组装并签名 apk 软件源（本地试签和 CI 发布共用这份）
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
    exit 1
fi
echo "使用 apk 工具: $APK"
"$APK" --version >/dev/null 2>&1
rc=$?
echo "apk 测试: rc=$rc"
if [ "$rc" -ne 0 ]; then
    echo "ERROR: apk 无法运行（rc=$rc）"
    exit 1
fi

VERSION="${RELEASE:-0.0.0}"
TOTAL=0

# 按架构子目录收集 .apk（dist/x86_64/*.apk, dist/aarch64_generic/*.apk）
for archdir in dist/*/; do
    [ -d "$archdir" ] || continue
    ARCH=$(basename "$archdir")
    # 跳过工具目录
    [ "$ARCH" = "apk-tool" ] && continue
    [ "$ARCH" = "repo" ] && continue

    # 只搜这一层的 .apk
    N=0
    for f in "$archdir"*.apk; do
        [ -f "$f" ] && N=$((N + 1))
    done
    [ "$N" -eq 0 ] && continue

    OUT="repo/$VERSION/$ARCH"
    mkdir -p "$OUT"

    for f in "$archdir"*.apk; do
        [ -f "$f" ] || continue
        cp "$f" "$OUT/"
        echo "  + $ARCH/$(basename "$f")"
    done

    # 签名并生成索引
    (cd "$OUT" && "$APK" mkndx --root . --keys-dir . \
        --sign "$KEY" --allow-untrusted --output packages.adb ./*.apk) || {
        echo "ERROR: apk mkndx 失败 ($ARCH)"
        exit 1
    }
    echo "  ✓ $ARCH: $N 个包"
    TOTAL=$((TOTAL + N))
done

echo "收集到 $TOTAL 个 .apk 文件"
if [ "$TOTAL" -eq 0 ]; then
    echo "ERROR: 没有 .apk 文件"
    echo "  dist/ 结构:"
    find dist -name '*.apk' -o -name 'apk-bin' | head -10
    exit 1
fi

# 导出公钥
if [ -f "${KEY}.pub" ]; then
    cp "${KEY}.pub" repo/hih.pem
fi

# 生成 version.json（hih-update 从 latest/download 读这个）
printf '{"version":"%s","date":"%s","files":[' "$VERSION" "$(date -u +%Y-%m-%dT%H:%M:%SZ)" > repo/version.json
FIRST=1
for f in $(find repo/$VERSION -name '*.apk' -o -name 'packages.adb' | sort); do
    [ $FIRST -eq 0 ] && printf ',' >> repo/version.json
    printf '"%s"' "${f#repo/}" >> repo/version.json
    FIRST=0
done
printf ']}' >> repo/version.json

echo ""
echo "软件源组装完成:"
find repo -type f | sort