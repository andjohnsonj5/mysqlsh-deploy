#!/bin/bash
set -euo pipefail

export DEBIAN_FRONTEND=noninteractive

if [[ "${EUID}" -ne 0 ]]; then
  echo "error: please run as root." >&2
  exit 1
fi

SOURCE_FILE="/etc/apt/sources.list.d/mysql-community.list"
KEYRING_DIR="/etc/apt/keyrings"
KEYRING_FILE="${KEYRING_DIR}/mysql.gpg"
MYSQL_KEY_URL="https://repo.mysql.com/RPM-GPG-KEY-mysql-2025"

echo "[1/5] preparing keyring directory..."
install -d -m 0755 "${KEYRING_DIR}"

echo "[2/5] downloading MySQL APT signing key..."
curl --fail --silent --show-error --connect-timeout 10 --max-time 60 \
  "${MYSQL_KEY_URL}" -o /tmp/mysql-apt-signing.key
gpg --dearmor --yes -o "${KEYRING_FILE}" /tmp/mysql-apt-signing.key
chmod 0644 "${KEYRING_FILE}"

echo "[3/5] writing MySQL APT source..."
cat > "${SOURCE_FILE}" <<EOF
deb [signed-by=${KEYRING_FILE}] https://mirrors4.tuna.tsinghua.edu.cn/mysql/apt/debian trixie mysql-8.4-lts mysql-tools mysql-tools-preview
EOF

echo "[4/5] updating apt index..."
apt-get update

echo "[5/5] installing mysql-shell..."
apt-get install -y mysql-shell

echo "install success. mysqlsh info:"
mysqlsh --version
command -v mysqlsh
