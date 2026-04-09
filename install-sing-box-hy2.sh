#!/usr/bin/env bash
set -euo pipefail

export DEBIAN_FRONTEND=noninteractive

PORT="${PORT:-33443}"
MASQUERADE_URL="${MASQUERADE_URL:-https://www.bing.com}"
CERT_CN="${CERT_CN:-www.bing.com}"
ALPN="${ALPN:-h3}"

apt-get update
apt-get install -y curl wget openssl ca-certificates

ARCH="$(dpkg --print-architecture)"
VERSION="$(curl -fsSL https://api.github.com/repos/SagerNet/sing-box/releases/latest | grep tag_name | cut -d '"' -f 4 | sed 's/^v//')"

wget -qO /tmp/sing-box.deb "https://github.com/SagerNet/sing-box/releases/download/v${VERSION}/sing-box_${VERSION}_linux_${ARCH}.deb"
dpkg -i /tmp/sing-box.deb
sing-box version

mkdir -p /etc/sing-box/cert

grep -qxF "net.core.default_qdisc=fq" /etc/sysctl.conf || echo "net.core.default_qdisc=fq" >> /etc/sysctl.conf
grep -qxF "net.ipv4.tcp_congestion_control=bbr" /etc/sysctl.conf || echo "net.ipv4.tcp_congestion_control=bbr" >> /etc/sysctl.conf
sysctl -p >/dev/null

openssl ecparam -genkey -name prime256v1 -out /etc/sing-box/cert/private.key
openssl req -new -x509 -days 36500 -key /etc/sing-box/cert/private.key -out /etc/sing-box/cert/cert.pem -subj "/CN=${CERT_CN}"

PASSWORD="$(openssl rand -base64 16)"

cat > /etc/sing-box/config.json <<EOF
{
  "log": {
    "level": "warn",
    "timestamp": true
  },
  "inbounds": [
    {
      "type": "hysteria2",
      "tag": "hy2-in",
      "listen": "::",
      "listen_port": ${PORT},
      "users": [
        {
          "password": "${PASSWORD}"
        }
      ],
      "masquerade": "${MASQUERADE_URL}",
      "tls": {
        "enabled": true,
        "alpn": ["${ALPN}"],
        "certificate_path": "/etc/sing-box/cert/cert.pem",
        "key_path": "/etc/sing-box/cert/private.key"
      }
    }
  ],
  "outbounds": [
    {
      "type": "direct",
      "tag": "direct"
    }
  ]
}
EOF

chown -R sing-box:sing-box /etc/sing-box/cert
chmod 600 /etc/sing-box/cert/private.key

sing-box check -c /etc/sing-box/config.json
systemctl enable --now sing-box

PUBLIC_IP="$(curl -4fsSL https://api.ipify.org || true)"
SERVER="${PUBLIC_IP:-your_server_ip}"

printf "server=%s\nport=%s\npassword=%s\nsni=%s\nalpn=%s\ninsecure=1\nuri=hysteria2://%s@%s:%s/?sni=%s&insecure=1#sing-box-hy2\n" \
  "${SERVER}" "${PORT}" "${PASSWORD}" "${CERT_CN}" "${ALPN}" "${PASSWORD}" "${SERVER}" "${PORT}" "${CERT_CN}" | tee /root/sing-box-hy2-info.txt

sysctl net.ipv4.tcp_congestion_control
ss -ulnp | grep "${PORT}" || true
systemctl --no-pager --full status sing-box | sed -n '1,12p'

rm -f /tmp/sing-box.deb
