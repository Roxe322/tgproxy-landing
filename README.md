# tgproxy-landing

Static landing for sharing Telegram proxies. Deployed on DigitalOcean App Platform (static site, auto-deploy from `main`), served at `tgproxy.roxe.dev`.

## Routes

| Path | Behaviour |
| --- | --- |
| `/` | Chooser page: both proxy types with short explanations, no auto-redirect |
| `/tls/` | Auto-opens the regular MTProto proxy (FakeTLS, `tg://proxy`); works in every Telegram client |
| `/web/` | Auto-opens the WEB proxy (`tg://webproxy`, HTTPS on 443); recent Telegram Desktop and iOS only |

Share `/tls/` or `/web/` for one-tap setup, or `/` when the recipient should choose.

## Secrets

Proxy links contain secrets and are **not** stored in this public repo. Pages contain the placeholders `__TG_PROXY_URL__` and `__TG_WEBPROXY_URL__`, and `build.sh` writes the filled-in pages to `dist/` at build time.

App Platform settings (component → Settings):

- **Build command:** `bash build.sh`
- **Output directory:** `dist`
- **Environment variables** (scope *Build time*, *Encrypt* ticked):
  - `TG_PROXY_URL` — `tg://proxy?server=…&port=…&secret=ee…`
  - `TG_WEBPROXY_URL` — `tg://webproxy?server=…&secret=dd…`

`build.sh` fails if a variable is missing, has the wrong scheme, or a placeholder survives. A broken config therefore never goes live; App Platform keeps serving the previous deployment.

To rotate a secret, update the env var and redeploy. No commit is needed.

## Local check

```bash
TG_PROXY_URL='tg://proxy?server=example.com&port=443&secret=ee00' \
TG_WEBPROXY_URL='tg://webproxy?server=example.com&secret=dd00' \
bash build.sh && ls -R dist
```
