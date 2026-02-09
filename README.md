# mysqlsh-deploy

在 Debian 13 (trixie) 上通过清华 TUNA MySQL APT 镜像安装 `mysql-shell`（`mysqlsh`）的可复用脚本与排障文档。

## 目录说明

- `install_mysqlsh_tuna.sh`：一键安装脚本（自动导入 key、写入源、安装并验证）
- `MYSQLSH_INSTALL_LOG.md`：本次实际安装与排障的完整记录（含关键命令）

## 适用环境

- 系统：Debian 13 (trixie)
- 权限：需要 root 或 sudo
- 网络：可访问
  - `https://mirrors4.tuna.tsinghua.edu.cn`
  - `https://repo.mysql.com`

## 快速开始

```bash
sudo ./install_mysqlsh_tuna.sh
```

安装后验证：

```bash
mysqlsh --version
command -v mysqlsh
```

## 脚本会做什么

1. 创建 `/etc/apt/keyrings`
2. 下载并导入 `RPM-GPG-KEY-mysql-2025`
3. 写入源：

   ```text
   deb [signed-by=/etc/apt/keyrings/mysql.gpg] https://mirrors4.tuna.tsinghua.edu.cn/mysql/apt/debian trixie mysql-8.4-lts mysql-tools mysql-tools-preview
   ```

4. 执行 `apt-get update`
5. 执行 `apt-get install -y mysql-shell`
6. 输出 `mysqlsh` 版本和路径

## 常见问题

- **key 过期/签名失败**：优先检查是否使用 `RPM-GPG-KEY-mysql-2025`
- **组件不存在**：`trixie` 下应使用 `mysql-8.4-lts`，不是 `mysql-8.4`

详细排障过程见：`MYSQLSH_INSTALL_LOG.md`

## 分支说明

当前仓库工作分支与远程默认分支均为 `dev`。
