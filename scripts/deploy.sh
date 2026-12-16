#!/bin/sh
# Build the site for the Node target and install it on this box.
# Live setup: nginx (kuureki.com) -> 127.0.0.1:8471 -> upwind node server
#             unit: kuureki-website.service, files: /opt/kuureki-website
set -eu

cd "$(dirname "$0")/.."

# The adapter's preview/dev loaders need Node >= 26; the build does too.
export PATH=/root/.hermes/tools/node-26.12.1-linux-x64/bin:$PATH

bun run build --target=node

rsync -a --delete .arkor/node/ /opt/kuureki-website/
chown -R kuureki:kuureki /opt/kuureki-website
systemctl restart kuureki-website.service

# Wait for it to answer before calling the deploy done.
for _ in $(seq 1 20); do
  if curl -fsS -o /dev/null --max-time 3 http://127.0.0.1:8471/; then
    echo "deployed: $(date -u +%FT%TZ)"
    exit 0
  fi
  sleep 1
done
echo "server did not answer on 127.0.0.1:8471" >&2
systemctl status kuureki-website.service --no-pager -n 20 >&2 || true
exit 1
