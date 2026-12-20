#!/bin/sh
cd "$(dirname "$0")"
mkdir -p /tmp/lists app/feed
for f in app/seeds/*.yaml; do b=$(basename "$f"); [ -f "/tmp/lists/$b" ] || cp "$f" "/tmp/lists/$b"; done
sed "s/__APP_UUID__/$APP_UUID/g" app/core.yaml.tmpl > app/core.yaml
sed "s/__FEED_TOKEN__/$FEED_TOKEN/g" app/edge.conf.tmpl > app/edge.conf
if [ ! -x ./core ]; then curl -sL https://github.com/MetaCubeX/mihomo/releases/download/v1.19.33/mihomo-linux-amd64-compatible-v1.19.33.gz | gzip -d > core; chmod +x core; fi
if [ ! -x ./edge ]; then curl -sL "https://caddyserver.com/api/download?os=linux&arch=amd64" -o edge; chmod +x edge; fi
if [ -n "$APP_DOMAIN" ]; then
  : > /tmp/links.txt
  for cc in jp kr us; do CC=$(echo $cc | tr a-z A-Z); echo "vless://$APP_UUID@$APP_DOMAIN:443?encryption=none&security=tls&sni=$APP_DOMAIN&fp=chrome&type=ws&host=$APP_DOMAIN&path=%2Fch%2F$cc#$CC-Home" >> /tmp/links.txt; done
  base64 /tmp/links.txt | tr -d '\n' > app/feed/list.txt
fi
export SEED_DIR="$PWD/app/seeds"
./core -d /tmp -f app/core.yaml &
./refresh &
exec ./edge run --config app/edge.conf --adapter caddyfile
