FROM node:22-bookworm

# 安装X11、VNC和Electron依赖（不安装novnc包，后面手动安装）
RUN apt-get update && apt-get install -y \
    xvfb \
    x11vnc \
    fluxbox \
    websockify \
    libgtk-3-0 \
    libnotify4 \
    libnss3 \
    libxss1 \
    libxtst6 \
    xdg-utils \
    libatspi2.0-0 \
    libdrm2 \
    libgbm1 \
    libasound2 \
    fonts-noto-cjk \
    dbus-x11 \
    git \
    && rm -rf /var/lib/apt/lists/*

# 手动安装noVNC
RUN git clone --depth 1 https://github.com/novnc/noVNC.git /usr/share/novnc \
    && ln -s /usr/share/novnc/vnc.html /usr/share/novnc/index.html

WORKDIR /app

# 复制package文件
COPY package*.json ./
COPY renderer/package*.json ./renderer/

# 安装依赖
RUN npm install && npm --prefix renderer install

# 复制源码
COPY . .

# 构建
RUN npm --prefix renderer run build && npm run build

# 启动脚本
COPY docker-entrypoint.sh /docker-entrypoint.sh
RUN chmod +x /docker-entrypoint.sh

# noVNC端口8000, API端口8080
EXPOSE 8000 8080

ENV DISPLAY=:99

ENTRYPOINT ["/docker-entrypoint.sh"]
