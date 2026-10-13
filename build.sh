#!/usr/bin/env bash
# Abracadabra 静态站构建：下载上游 release 的 fastdeploy 包 → 解压为 site/
# 由 LazyCat GitHub Action 的 buildscript 在每次构建时执行
set -euo pipefail

VERSION="${LAZYCAT_VERSION:-${VERSION:-}}"
echo "==> building Abracadabra version: ${VERSION:-<unset>}"

# 版本形如 3.5.5（来自 package.yml），上游 tag 形如 V3.5.5
if [ -z "$VERSION" ]; then
  echo "ERROR: version is required (set package.yml version or pass LAZYCAT_VERSION)" >&2
  exit 1
fi
TAG="V${VERSION}"

rm -rf site upstream-pkg.zip
ZIP_URL="https://github.com/SheepChef/Abracadabra/releases/download/${TAG}/fastdeploy_${VERSION}.zip"

echo "==> downloading ${ZIP_URL}"
curl -fsSL --retry 3 --retry-delay 2 -o upstream-pkg.zip "$ZIP_URL"

# 记录并校验资产摘要（与 release 公布值比对，防止下载损坏/被替换）
ACTUAL_SHA="$(sha256sum upstream-pkg.zip | cut -d' ' -f1)"
echo "==> fastdeploy sha256: ${ACTUAL_SHA}"
if [ -n "${FASTDEPLOY_SHA256:-}" ] && [ "${FASTDEPLOY_SHA256}" != "${ACTUAL_SHA}" ]; then
  echo "ERROR: sha256 mismatch (expected ${FASTDEPLOY_SHA256}, got ${ACTUAL_SHA})" >&2
  exit 1
fi

mkdir -p site
echo "==> extracting to site/"
python3 - <<'PY'
import zipfile
with zipfile.ZipFile("upstream-pkg.zip") as z:
    names = z.namelist()
    for n in names:
        # 防目录穿越
        if n.startswith("/") or ".." in n.split("/"):
            raise SystemExit(f"unsafe path in archive: {n}")
    z.extractall("site")
    print(f"extracted {len(names)} entries")
PY

# 完整性校验：必须是可用的静态站，否则 fail（避免发布空包）
if [ ! -f site/index.html ]; then
  echo "ERROR: site/index.html missing after extraction" >&2
  ls -la site | head -20 >&2
  exit 1
fi
ASSET_COUNT="$(find site -type f | wc -l)"
echo "==> static site ready: $(du -sh site | cut -f1), ${ASSET_COUNT} files"
if [ "${ASSET_COUNT}" -lt 10 ]; then
  echo "ERROR: too few files (${ASSET_COUNT}) in the extracted site" >&2
  exit 1
fi
