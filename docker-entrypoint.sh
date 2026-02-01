#!/bin/bash
set -e

export DISPLAY=:99

# 清理旧锁文件
rm -f /tmp/.X99-lock

# 启动Xvfb
Xvfb :99 -screen 0 1280x800x24 &
sleep 2

# 启动fluxbox
fluxbox &
sleep 1

# 启动VNC
x11vnc -display :99 -forever -nopw -listen 0.0.0.0 -rfbport 5900 &
sleep 1

# 启动noVNC
websockify --web=/usr/share/novnc/ 0.0.0.0:8000 localhost:5900 &
sleep 1

# 启动ProxyLLM (用--no-sandbox因为在容器中运行)
cd /app
exec npx electron . --no-sandbox
