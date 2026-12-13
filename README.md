# Tailscale 自建 DERP 服务器

本项目使用 GitHub Actions 在云端构建 Docker 镜像，并自动导出 `amd64` 和 `arm64` 两种架构的镜像文件。下载对应的镜像压缩包后，可以直接导入你的 NAS、服务器、软路由或其他设备运行，无需在设备上安装构建环境。

支持自定义非标准端口、手动加载自备 SSL 证书，并可配合 Lucky 等工具进行 TCP 四层转发。

## ✨ 特性

- **云端构建**：通过 GitHub Actions 构建镜像，设备只需下载、解压并导入。
- **多架构支持**：同时提供 `amd64` 和 `arm64` 镜像产物。
- **运行轻量**：采用多阶段构建，最终运行在 `alpine:3.20` 镜像中。
- **非标端口**：完全支持在宿主机上使用 1024 以上的高位端口，避开需要 Root 权限的 80/443 端口。
- **证书自由**：支持 `manual` 模式，直接读取宿主机挂载的证书文件，无需容器内自动签发。
- **防白嫖机制**：预留 `--verify-clients` 参数，配合本地 `tailscaled` 可防止服务器被他人免费蹭流量。

## 通过 GitHub Actions 构建镜像

1. 打开仓库的 **Actions** 页面。
2. 在左侧选择 **Build DERP Server Image (Multi-Arch)**。
3. 点击 **Run workflow**，选择分支并确认运行。
4. 工作流会使用 Tailscale 最新正式版分别构建：
   - `tailscale-derp-image-amd64`
   - `tailscale-derp-image-arm64`
5. 构建完成后，从对应的 Artifact 下载压缩包。

产物文件名格式如下：

```text
tailscale-derp-vX.Y.Z-amd64.tar.gz
tailscale-derp-vX.Y.Z-arm64.tar.gz
```

请选择与你的设备 CPU 架构相符的文件：大多数 NAS 或服务器使用 `amd64`，部分 ARM NAS、软路由和开发板使用 `arm64`。

## 导入并运行

将下载的压缩包上传到设备，在文件所在目录执行：

```bash
# 解压镜像文件
gunzip tailscale-derp-vX.Y.Z-amd64.tar.gz

# 导入 Docker 镜像
docker load -i tailscale-derp-vX.Y.Z-amd64.tar

# 确认镜像已导入
docker images | grep tailscale-derp
```

下载的压缩包是 GitHub Actions Artifact，解压后还会得到以上 `.tar.gz` 文件；使用操作系统的归档工具解压或执行 `gunzip` 均可。

准备证书目录：

```text
.
└── certs/
    ├── derp.yourdomain.com.crt  # 你的证书 (Fullchain)
    └── derp.yourdomain.com.key  # 你的私钥 (Privkey)
```

然后将下面命令中的域名、版本号和证书文件名替换为你的实际值：

```bash
docker run -d \
  --name tailscale-derp \
  --restart unless-stopped \
  -p 8443:8443/tcp \
  -p 3478:3478/udp \
  -v "$(pwd)/certs:/etc/derp/certs:ro" \
  tailscale-derp:vX.Y.Z \
  --hostname=derp.yourdomain.com \
  --a=:8443 \
  --http-port=-1 \
  --certmode=manual \
  --certdir=/etc/derp/certs \
  --stun-port=3478
```

容器启动后可通过以下命令查看日志：

```bash
docker logs -f tailscale-derp
```

## 使用 Docker Compose

仓库中的 `docker-compose.yml` 可直接用于从源码构建，也可用于已导入的镜像。若只使用已导入的镜像，将其中的 `build: .` 修改为：

```yaml
image: tailscale-derp:vX.Y.Z
```

再根据实际域名和证书目录修改配置，然后启动：

```bash
docker compose up -d
docker compose logs -f
```

## 启用客户端校验（可选）

`docker-compose.yml` 中的 `--verify-clients=true` 需要容器能够访问设备上的 `tailscaled` Socket。配置共享卷后，确保宿主机已经运行 Tailscale，并为 DERP 容器挂载 Socket：

```yaml
volumes:
  - /var/run/tailscale:/var/run/tailscale:ro
```

如果设备上没有运行 `tailscaled`，请删除 `--verify-clients=true`。
