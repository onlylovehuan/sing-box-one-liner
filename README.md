# sing-box-one-liner

一条命令完成 Debian/Ubuntu VPS 上的 sing-box + Hysteria2 安装、BBR 开启、自签名证书生成、配置写入、服务启动和连接信息输出。

## 一行命令

```bash
sudo bash -lc 'set -euo pipefail; export DEBIAN_FRONTEND=noninteractive; apt-get update; apt-get install -y curl wget openssl ca-certificates; ARCH="$(dpkg --print-architecture)"; VERSION="$(curl -fsSL https://api.github.com/repos/SagerNet/sing-box/releases/latest | grep tag_name | cut -d "\"" -f 4 | sed "s/^v//")"; wget -qO /tmp/sing-box.deb "https://github.com/SagerNet/sing-box/releases/download/v${VERSION}/sing-box_${VERSION}_linux_${ARCH}.deb"; dpkg -i /tmp/sing-box.deb; sing-box version; mkdir -p /etc/sing-box/cert; grep -qxF "net.core.default_qdisc=fq" /etc/sysctl.conf || echo "net.core.default_qdisc=fq" >> /etc/sysctl.conf; grep -qxF "net.ipv4.tcp_congestion_control=bbr" /etc/sysctl.conf || echo "net.ipv4.tcp_congestion_control=bbr" >> /etc/sysctl.conf; sysctl -p >/dev/null; openssl ecparam -genkey -name prime256v1 -out /etc/sing-box/cert/private.key; openssl req -new -x509 -days 36500 -key /etc/sing-box/cert/private.key -out /etc/sing-box/cert/cert.pem -subj "/CN=www.bing.com"; PASSWORD="$(openssl rand -base64 16)"; printf "%s" "{\"log\":{\"level\":\"warn\",\"timestamp\":true},\"inbounds\":[{\"type\":\"hysteria2\",\"tag\":\"hy2-in\",\"listen\":\"::\",\"listen_port\":33443,\"users\":[{\"password\":\"${PASSWORD}\"}],\"masquerade\":\"https://www.bing.com\",\"tls\":{\"enabled\":true,\"alpn\":[\"h3\"],\"certificate_path\":\"/etc/sing-box/cert/cert.pem\",\"key_path\":\"/etc/sing-box/cert/private.key\"}}],\"outbounds\":[{\"type\":\"direct\",\"tag\":\"direct\"}]}" > /etc/sing-box/config.json; chown -R sing-box:sing-box /etc/sing-box/cert; chmod 600 /etc/sing-box/cert/private.key; sing-box check -c /etc/sing-box/config.json; systemctl enable --now sing-box; PUBLIC_IP="$(curl -4fsSL https://api.ipify.org || true)"; printf "server=%s\nport=33443\npassword=%s\nsni=www.bing.com\nalpn=h3\ninsecure=1\nuri=hysteria2://%s@%s:33443/?sni=www.bing.com&insecure=1#sing-box-hy2\n" "${PUBLIC_IP:-your_server_ip}" "${PASSWORD}" "${PASSWORD}" "${PUBLIC_IP:-your_server_ip}" | tee /root/sing-box-hy2-info.txt; sysctl net.ipv4.tcp_congestion_control; ss -ulnp | grep 33443 || true; systemctl --no-pager --full status sing-box | sed -n "1,12p"; rm -f /tmp/sing-box.deb'
```

## 执行结果

成功后会在终端和 `/root/sing-box-hy2-info.txt` 输出以下信息：

- `server`
- `port`
- `password`
- `sni`
- `alpn`
- `insecure`
- `uri`

客户端导入时，自签名证书需要允许不安全连接。

## 本地仓库

预留远端仓库：

- GitHub 用户名：`onlylovehuan`
- 仓库名：`sing-box-one-liner`
- 可见性：`public`

## 后续推送

1. 在 GitHub 网页新建空仓库 `onlylovehuan/sing-box-one-liner`
2. 本地进入当前目录后执行：

```bash
git init
git branch -M main
git add .
git commit -m "Initial commit"
git remote add origin https://github.com/onlylovehuan/sing-box-one-liner.git
git push -u origin main
```
