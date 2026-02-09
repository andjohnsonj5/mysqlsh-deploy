# MySQL Shell 安装与排障记录（Debian 13 trixie）

记录时间：2026-02-08

## 目标

在 Debian 13（trixie）环境中安装 `mysql-shell`，确保 `mysqlsh` 命令可用。

## 最终结果

- 安装成功：`mysql-shell 8.4.8-1debian13`
- 命令可用：`/usr/bin/mysqlsh`
- 版本验证：`mysqlsh   Ver 8.4.8 for Linux on x86_64 - for MySQL 8.4.8`

## 环境确认命令

```bash
cat /etc/os-release
apt-cache policy mysql-shell || true
ls -l /etc/apt/sources.list.d
```

## 排障全流程（含命令）

### 1) 写入初始源并更新索引

```bash
cat > /etc/apt/sources.list.d/mysql-community.list <<'EOF'
deb https://mirrors4.tuna.tsinghua.edu.cn/mysql/apt/debian trixie mysql-8.4 mysql-tools
EOF

apt-get update
```

报错要点：

- 缺少 key：`BCA43417C3B485DD128EC6D4B7B3B788A8D3785C`

### 2) 导入签名 key（第一次尝试，失败）

```bash
install -d -m 0755 /etc/apt/keyrings
curl --fail --silent --show-error --connect-timeout 10 --max-time 60 \
  https://repo.mysql.com/RPM-GPG-KEY-mysql-2023 -o /tmp/mysql-2023.key
gpg --dearmor --yes -o /etc/apt/keyrings/mysql.gpg /tmp/mysql-2023.key
chmod 0644 /etc/apt/keyrings/mysql.gpg

cat > /etc/apt/sources.list.d/mysql-community.list <<'EOF'
deb [signed-by=/etc/apt/keyrings/mysql.gpg] https://mirrors4.tuna.tsinghua.edu.cn/mysql/apt/debian trixie mysql-8.4 mysql-tools
EOF

apt-get update
```

报错要点：

- `RPM-GPG-KEY-mysql-2023` 对应主 key 已过期（过期日期：2025-10-22）。

### 3) 检查并切换到新 key（成功）

查看 key 有效期：

```bash
curl --fail --silent --show-error --connect-timeout 10 --max-time 30 \
  https://repo.mysql.com/RPM-GPG-KEY-mysql-2025 -o /tmp/mysql-2025.key
gpg --show-keys /tmp/mysql-2025.key
```

可见有效期到：`2027-10-23`。

切换 key 并更新：

```bash
gpg --dearmor --yes -o /etc/apt/keyrings/mysql.gpg /tmp/mysql-2025.key
chmod 0644 /etc/apt/keyrings/mysql.gpg
apt-get update
```

此时仍有警告：组件 `mysql-8.4` 不存在。

### 4) 修正组件名（关键）

先查看仓库实际组件：

```bash
grep -R "^Components:" /var/lib/apt/lists/*mysql*InRelease
```

实际包含：`mysql-8.4-lts`（而不是 `mysql-8.4`）。

修正源配置：

```bash
cat > /etc/apt/sources.list.d/mysql-community.list <<'EOF'
deb [signed-by=/etc/apt/keyrings/mysql.gpg] https://mirrors4.tuna.tsinghua.edu.cn/mysql/apt/debian trixie mysql-8.4-lts mysql-tools mysql-tools-preview
EOF

apt-get update
apt-cache policy mysql-shell
```

`mysql-shell` 候选版本出现：`8.4.8-1debian13`。

### 5) 安装并验证

```bash
DEBIAN_FRONTEND=noninteractive apt-get install -y mysql-shell
mysqlsh --version
command -v mysqlsh
```

## 生效后的 APT 源配置

文件：`/etc/apt/sources.list.d/mysql-community.list`

```text
deb [signed-by=/etc/apt/keyrings/mysql.gpg] https://mirrors4.tuna.tsinghua.edu.cn/mysql/apt/debian trixie mysql-8.4-lts mysql-tools mysql-tools-preview
```

## 一键复用脚本

文件：`./install_mysqlsh_tuna.sh`

功能：

- 自动导入有效 MySQL key（2025 key）
- 自动写入可用组件配置
- 自动安装并验证 `mysqlsh`

执行：

```bash
sudo ./install_mysqlsh_tuna.sh
```

## 快速命令摘要

```bash
DEBIAN_FRONTEND=noninteractive apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y mysql-shell
mysqlsh --version
```
