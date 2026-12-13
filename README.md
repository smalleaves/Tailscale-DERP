# Tailscale 自建 DERP 服务器 (Docker 多阶段构建版)

本项目提供了一个轻量、高效的 Tailscale DERP (Detour Encrypted Routing Protocol) 服务器 Docker 部署方案。通过多阶段构建和固定版本依赖，确保生成的镜像体积最小化且运行稳定。

支持自定义非标准端口、手动加载自备 SSL 证书，并可无缝配合 Lucky 等工具进行 TCP 四层转发。

## ✨ 特性

- **极致轻量**：采用 `Go 1.27` 编译，最终运行在 `alpine:3.20` 镜像中，体积仅约 20MB。
- **国内加速**：Dockerfile 内置了 Go 模块代理与 Docker 镜像加速源，方便国内环境快速构建。
- **非标端口**：完全支持在宿主机上使用 1024 以上的高位端口，避开需要 Root 权限的 80/443 端口。
- **证书自由**：支持 `manual` 模式，直接读取宿主机挂载的证书文件，无需容器内自动签发。
- **防白嫖机制**：预留 `--verify-clients` 参数，配合本地 `tailscaled` 可防止服务器被他人免费蹭流量。

## 📂 目录结构

在部署前，请确保你的目录结构如下：

```text
.
├── Dockerfile
├── docker-compose.yml
└── certs/
    ├── derp.yourdomain.com.crt  # 你的证书 (Fullchain)
    └── derp.yourdomain.com.key  # 你的私钥 (Privkey)
