#!/usr/bin/env bash
# =============================================================================
# 安装 / 校正 arelore.com SSL 证书
#
# 【与服务器实际布局对齐】你当前机器上是这样的：
#   /etc/nginx/ssl/arelore.com.pem
#   /etc/nginx/ssl/arelore.com.key
#   /etc/nginx/conf.d/arelore.conf
#
# 注意：证书文件直接放在 /etc/nginx/ssl/ 下，不是 /etc/nginx/ssl/arelore.com/ 子目录。
# arelore.conf 里的 ssl_certificate 路径必须与此一致。
#
# 【用法】
#   # 证书已在 /etc/nginx/ssl/*.pem|key 时：只校正权限
#   bash /etc/nginx/ssl/安装证书.sh
#
#   # 从下载包安装（仓库同步过来的 arelore.com_nginx/）
#   cd /opt/nginx-setup && bash 安装证书.sh
#
#   # 装证书 + 用同级 arelore.conf 覆盖 conf.d 并 reload
#   bash 安装证书.sh --apply-conf
#
# 改完配置后也可手动：
#   sudo nginx -t && sudo systemctl reload nginx
# =============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SSL_DIR="/etc/nginx/ssl"
PEM_DST="${SSL_DIR}/arelore.com.pem"
KEY_DST="${SSL_DIR}/arelore.com.key"
NGINX_CONF_DST="/etc/nginx/conf.d/arelore.conf"
PEM_NAME="arelore.com.pem"
KEY_NAME="arelore.com.key"

# 找一对可用的 pem+key 所在「目录」
find_cert_dir() {
  local candidates=(
    "${SCRIPT_DIR}/arelore.com_nginx"          # 仓库下载包
    "${SSL_DIR}"                               # 你现在的布局：ssl 根目录已有 pem/key
    "${SSL_DIR}/arelore.com"                   # 旧布局：子目录
    "${SCRIPT_DIR}"                            # 脚本旁边直接放了 pem/key
    "$(pwd)/arelore.com_nginx"
    "$(pwd)"
  )
  local d
  for d in "${candidates[@]}"; do
    if [[ -f "${d}/${PEM_NAME}" && -f "${d}/${KEY_NAME}" ]]; then
      printf '%s\n' "${d}"
      return 0
    fi
  done
  return 1
}

CERT_SRC="$(find_cert_dir || true)"
if [[ -z "${CERT_SRC}" ]]; then
  cat >&2 << EOF
找不到 ${PEM_NAME} / ${KEY_NAME}。

期望最终路径：
  ${PEM_DST}
  ${KEY_DST}

可把火山引擎 Nginx 包放到脚本同级 arelore.com_nginx/，或直接放到 ${SSL_DIR}/。
当前脚本目录: ${SCRIPT_DIR}
EOF
  exit 1
fi

echo "证书源: ${CERT_SRC}/${PEM_NAME}"
echo "      + ${CERT_SRC}/${KEY_NAME}"
echo "安装到: ${PEM_DST}"
echo "      + ${KEY_DST}"

sudo mkdir -p "${SSL_DIR}"
if [[ "${CERT_SRC}/${PEM_NAME}" != "${PEM_DST}" ]]; then
  sudo cp "${CERT_SRC}/${PEM_NAME}" "${PEM_DST}"
fi
if [[ "${CERT_SRC}/${KEY_NAME}" != "${KEY_DST}" ]]; then
  sudo cp "${CERT_SRC}/${KEY_NAME}" "${KEY_DST}"
fi
sudo chmod 644 "${PEM_DST}"
sudo chmod 600 "${KEY_DST}"
sudo chown root:root "${PEM_DST}" "${KEY_DST}"

echo "OK 证书就绪"

NGINX_CONF_SRC=""
if [[ -f "${SCRIPT_DIR}/arelore.conf" ]]; then
  NGINX_CONF_SRC="${SCRIPT_DIR}/arelore.conf"
elif [[ -f "/etc/nginx/conf.d/arelore.conf" ]]; then
  # 配置已在 conf.d，--apply-conf 仅 reload
  NGINX_CONF_SRC="/etc/nginx/conf.d/arelore.conf"
fi

if [[ "${1:-}" == "--apply-conf" ]]; then
  if [[ -z "${NGINX_CONF_SRC}" ]]; then
    echo "找不到 arelore.conf，请先放到脚本同级或 ${NGINX_CONF_DST}" >&2
    exit 1
  fi
  if [[ "${NGINX_CONF_SRC}" != "${NGINX_CONF_DST}" ]]; then
    sudo cp "${NGINX_CONF_SRC}" "${NGINX_CONF_DST}"
    echo "已写入 ${NGINX_CONF_DST}"
  fi
  sudo nginx -t
  sudo systemctl reload nginx
  echo "nginx 已 reload"
else
  echo "证书已就位。请确认 ${NGINX_CONF_DST} 里是："
  echo "  ssl_certificate     ${PEM_DST};"
  echo "  ssl_certificate_key ${KEY_DST};"
  echo "然后执行：sudo nginx -t && sudo systemctl reload nginx"
fi
