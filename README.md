# sing-box-one-liner

一条命令完成 Debian/Ubuntu VPS 上的 sing-box + Hysteria2 安装、BBR 开启、自签名证书生成、配置写入、服务启动和连接信息输出。

## 推荐的一行命令

```bash
curl -fsSL https://raw.githubusercontent.com/onlylovehuan/sing-box-one-liner/main/install-sing-box-hy2.sh | sudo bash
```

这个版本更短，更适合放在 README 里展示。原理是直接下载本仓库里的安装脚本并执行。

## 可选参数

默认端口是 `33443`，也可以在执行时覆盖：

```bash
curl -fsSL https://raw.githubusercontent.com/onlylovehuan/sing-box-one-liner/main/install-sing-box-hy2.sh | sudo PORT=443 bash
```

## 执行结果

成功后会在终端和 `/root/sing-box-hy2-info.txt` 输出：

- `server`
- `port`
- `password`
- `sni`
- `alpn`
- `insecure=1`
- `uri`

客户端导入时，自签名证书需要开启**允许不安全**。

## 仓库文件

- `install-sing-box-hy2.sh`：完整安装脚本
- `one-liner.txt`：README 中使用的短命令
- `repo-info.txt`：仓库元信息
