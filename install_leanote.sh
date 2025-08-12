#!/bin/bash
set -e

# === 配置变量 ===
MONGO_VERSION="4.4"
LEANOTE_VERSION="latest"
LEANOTE_PORT="9000"
LEANOTE_DIR="$HOME/leanote"

echo "=== 更新系统 & 安装 Docker ==="
sudo apt update && sudo apt upgrade -y
sudo apt install -y docker.io docker-compose wget

# 创建目录
mkdir -p "$LEANOTE_DIR/mongo_data" "$LEANOTE_DIR/leanote/mongodb_backup" "$LEANOTE_DIR/leanote/conf"
cd "$LEANOTE_DIR"

echo "=== 下载 Leanote 初始数据 ==="
wget -O leanote_install_data.tar.gz http://sourceforge.net/projects/leanote-bin/files/2.6.1/leanote-linux-amd64-v2.6.1.bin.tar.gz/download
tar -zxvf leanote_install_data.tar.gz -C "$LEANOTE_DIR/leanote/mongodb_backup"

echo "=== 生成 docker-compose.yml ==="
cat > docker-compose.yml <<EOF
version: '3.1'
services:
  mongo:
    image: mongo:$MONGO_VERSION
    container_name: leanote-mongo
    restart: always
    volumes:
      - ./mongo_data:/data/db
      - ./leanote/mongodb_backup:/leanote/mongodb_backup
    networks:
      - leanote-net

  leanote:
    image: leanote/leanote:$LEANOTE_VERSION
    container_name: leanote-app
    restart: always
    ports:
      - "$LEANOTE_PORT:9000"
    volumes:
      - ./leanote/conf:/leanote/conf
    depends_on:
      - mongo
    networks:
      - leanote-net

networks:
  leanote-net:
    driver: bridge
EOF

echo "=== 启动 Docker 容器 ==="
docker-compose up -d

echo "=== 初始化 MongoDB 数据 ==="
docker exec -it leanote-mongo mongorestore -h localhost -d leanote --dir /leanote/mongodb_backup/leanote_install_data

echo "=== 安装完成 ==="
echo "浏览器访问: http://<服务器IP>:$LEANOTE_PORT"
echo "默认账号：admin"
echo "默认密码：abc123（请登录后立即修改）"
