# Portainer 部署 ProxyLLM 指南

## 方法一：通过 Stacks（推荐）

1. 进入 Portainer → **Stacks** → **Add stack**
2. 名称填写 `proxyllm`
3. 在 Web editor 中粘贴：

```yaml
services:
  proxyllm:
    image: c21xdx/proxyllm:latest
    container_name: proxyllm
    ports:
      - "8000:8000"
      - "8080:8080"
    volumes:
      - proxyllm-data:/app/data
      - proxyllm-logs:/app/logs
    security_opt:
      - seccomp:unconfined
    shm_size: '2gb'
    restart: unless-stopped

volumes:
  proxyllm-data:
  proxyllm-logs:
```

4. 点击 **Deploy the stack**

## 方法二：通过 Containers

1. 进入 Portainer → **Containers** → **Add container**
2. 填写：
   - **Name**: `proxyllm`
   - **Image**: `c21xdx/proxyllm:latest`
3. **Network ports configuration**:
   - `8000` → `8000`
   - `8080` → `8080`
4. **Advanced container settings**:
   - **Volumes**: 添加 `/app/data` 和 `/app/logs`
   - **Runtime & Resources** → **SHM size**: `2147483648`（2GB）
   - **Security/Host** → **Security options**: 添加 `seccomp:unconfined`
5. 点击 **Deploy the container**

## 自定义配置（可选）

如需修改 API 配置，创建本地 `config/rules.json` 文件：

```json
{
  "apiServerPort": 8080,
  "apiServerHost": "0.0.0.0",
  "requireApiKey": false,
  "apiKeys": [],
  "modelAliases": {},
  "defaultTargetUrl": "https://example.com"
}
```

然后在 Stack 中添加配置卷映射：

```yaml
services:
  proxyllm:
    image: c21xdx/proxyllm:latest
    container_name: proxyllm
    ports:
      - "8000:8000"
      - "8080:8080"
    volumes:
      - /path/to/config:/app/config    # 本地配置目录
      - proxyllm-data:/app/data
      - proxyllm-logs:/app/logs
    security_opt:
      - seccomp:unconfined
    shm_size: '2gb'
    restart: unless-stopped

volumes:
  proxyllm-data:
  proxyllm-logs:
```

## 部署后访问

| 服务 | 地址 |
|------|------|
| noVNC 远程桌面 | `http://your-ip:8000/vnc.html` |
| OpenAI 兼容 API | `http://your-ip:8080` |

## 验证部署

```bash
# 健康检查
curl http://your-ip:8080/health

# 获取模型列表
curl http://your-ip:8080/v1/models
```
