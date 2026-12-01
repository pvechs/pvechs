#!/usr/bin/env bash
# 一键安装/更新 pvechs 简体中文翻译（支持国内 GitHub 加速镜像自动回退）
# 用法（在 Proxmox 主机 root 下执行）：
#   curl -fsSL https://raw.githubusercontent.com/pvechs/pvechs/main/install.sh | bash -s -- pve
#   curl -fsSL https://raw.githubusercontent.com/pvechs/pvechs/main/install.sh | bash -s -- all
# 参数：pve | pbs | pmg | pdm | all；不带参数则按已安装的系统自动检测。

set -uo pipefail

BASE="https://raw.githubusercontent.com/pvechs/pvechs/main/release"
MIRRORS=(
  "https://ghfast.top/"
  "https://gh-proxy.com/"
  "https://githubproxy.cc/"
  ""
)

# 目标映射：系统 -> "目标文件|产物文件名|最小字节数"
declare -A TARGETS=(
  [pve]="/usr/share/pve-i18n/pve-lang-zh_CN.js|pve-lang-zh_CN.js|50000"
  [pbs]="/usr/share/pbs-i18n/pbs-lang-zh_CN.js|pbs-lang-zh_CN.js|30000"
  [pmg]="/usr/share/pmg-i18n/pmg-lang-zh_CN.js|pmg-lang-zh_CN.js|30000"
  [pdm]="/usr/share/pdm-i18n/catalog-zh_CN.mo|catalog-zh_CN.mo|100000"
)

detect_all() {
  local found=""
  for k in pve pbs pmg pdm; do
    local f="${TARGETS[$k]%%|*}"
    [ -e "$f" ] && found="$found $k"
  done
  echo "$found"
}

download() {
  local url_path="$1" out="$2" minsize="$3"
  local tmp="${out}.download.$$"
  for m in "${MIRRORS[@]}"; do
    local url="${m}${BASE}/${url_path}"
    if command -v curl >/dev/null 2>&1; then
      curl -fsSL --connect-timeout 10 --max-time 120 "$url" -o "$tmp" 2>/dev/null
    elif command -v wget >/dev/null 2>&1; then
      wget -q -T 10 -t 1 -O "$tmp" "$url" 2>/dev/null
    else
      echo "错误：需要 curl 或 wget" >&2
      return 1
    fi
    if [ -s "$tmp" ] && [ "$(wc -c < "$tmp")" -ge "$minsize" ]; then
      case "$url_path" in
        *.js) grep -q '__proxmox_i18n_msgcat__' "$tmp" || { rm -f "$tmp"; continue; } ;;
        *.mo) [ "$(head -c 4 "$tmp" | od -An -tx1 | tr -d ' \n')" = "de120495" ] || { rm -f "$tmp"; continue; } ;;
      esac
      mv "$tmp" "$out"
      echo "  下载成功（镜像：${m:-直连}）"
      return 0
    fi
    rm -f "$tmp"
  done
  echo "  下载失败：所有镜像均不可用或文件校验不通过" >&2
  return 1
}

main() {
  local arg="${1:-}"
  local targets=()
  case "$arg" in
    pve|pbs|pmg|pdm) targets=("$arg") ;;
    all) targets=(pve pbs pmg pdm) ;;
    "")
      local detected
      detected=$(detect_all)
      [ -z "$detected" ] && { echo "错误：未检测到已安装的 Proxmox 系统，请指定参数：pve/pbs/pmg/pdm/all" >&2; exit 1; }
      read -ra targets <<< "$detected"
      echo "自动检测到系统：${targets[*]}"
      ;;
    *) echo "错误：无效参数 '$arg'，可选：pve/pbs/pmg/pdm/all" >&2; exit 1 ;;
  esac

  local failed=0
  for k in "${targets[@]}"; do
    IFS='|' read -r target filename minsize <<< "${TARGETS[$k]}"
    echo "[$k] 目标：$target"
    if [ ! -e "$target" ]; then
      echo "  跳过：目标文件不存在（该系统可能未安装或版本不匹配）"
      continue
    fi
    if [ ! -e "${target}.bak" ]; then
      cp -p "$target" "${target}.bak" && echo "  已备份原文件：${target}.bak"
    else
      echo "  备份已存在，保留：${target}.bak"
    fi
    if download "$filename" "$target" "$minsize"; then
      echo "  [$k] 安装成功"
    else
      echo "  [$k] 安装失败，原文件未被修改" >&2
      failed=1
    fi
  done

  echo ""
  [ "$failed" -eq 0 ] && echo "全部完成。请刷新 Proxmox Web 界面（Ctrl+F5）以应用新翻译。" || { echo "部分系统安装失败。" >&2; exit 1; }
}

main "$@"
