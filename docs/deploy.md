# Deploying

The site is a Next.js build served by [Upwind](https://github.com/arkorlab/upwind)'s native Node
target, on the VPS, behind nginx. No Cloudflare Workers, no R2.

```
browser -> Cloudflare (proxied DNS) -> nginx :443 -> 127.0.0.1:8471 -> node server.mjs
```

## Where things live

| Thing | Where |
| --- | --- |
| Build artifact | `.arkor/node/` (relocatable, `server.mjs` runs directly) |
| Installed copy | `/opt/kuureki-website` (user `kuureki`) |
| Service | `kuureki-website.service` |
| Runtime cache | `/var/lib/kuureki/cache` (`UPWIND_NODE_CACHE_DIR`) |
| nginx vhost | `/etc/nginx/sites-available/kuureki.com` |
| Certificate | `/etc/letsencrypt/live/kuureki.com/` (DNS-01, auto-renews) |

## Deploy

```sh
bun run deploy          # scripts/deploy.sh: build --target=node, rsync, restart, health check
```

Needs root for the rsync into `/opt` and the restart. The script waits until the server
answers on `127.0.0.1:8471` before it reports success.

## Notes

- `upwind build` needs Node >= 26 (the adapter's loaders use `node:module` hooks).
  The launched server itself runs on the system Node 24.
- Static assets get `cache-control: public, max-age=31536000, immutable` from the
  runtime; there is no `public/_headers`.
- `upwind deploy` (Cloudflare) is not used: it requires an R2 bucket for its artifacts.
- Rollback: rebuild the previous commit and run `bun run deploy` again. The old
  Cloudflare Worker `kuureki` still exists with no custom domain attached.
