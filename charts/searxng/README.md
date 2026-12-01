# searxng Helm Chart

[![Docker Pulls](https://img.shields.io/docker/pulls/searxng/searxng.svg)](https://hub.docker.com/r/searxng/searxng/)

[SearXNG](https://searxng.org) is a privacy-respecting metasearch engine. This chart runs the official `searxng/searxng` image, with optional rate limiting backed by bundled or external Valkey.

## Install

```bash
kubectl create namespace searxng
kubectl create secret generic searxng-secret -n searxng \
  --from-literal=secret-key="$(openssl rand -hex 32)"

helm repo add m11s https://m11s-io.github.io/helm-charts
helm install searxng m11s/searxng -n searxng -f values.yaml
```

```yaml
searxng:
  baseURL: https://search.example.com      # required
  existingSecret:
    name: searxng-secret                   # required; key: secret-key
httpRoute:
  enabled: true
  parentRefs:
    - name: gateway
      namespace: gateway
  hostnames: [search.example.com]
```

## Settings

The chart renders `settings.yml` with `use_default_settings: true`, so upstream defaults and engines apply. A few common options have typed values (`searxng.instanceName`, `imageProxy`, `publicInstance`, `method`, `formats`, `debug`); anything else goes in `searxng.settings`, which is merged over them and wins on conflict:

```yaml
searxng:
  settings:
    search:
      safe_search: 1
      autocomplete: duckduckgo
```

See the [settings reference](https://docs.searxng.org/admin/settings/). The base URL, secret, and Valkey URL are passed as environment variables, not written to the ConfigMap.

## Rate limiting

`limiter.enabled=true` requires Valkey; rendering fails without one. Either bundle it:

```yaml
limiter:
  enabled: true
valkey:
  enabled: true     # official valkey-io/valkey-helm subchart; configure it under `valkey`
```

or point at your own with `valkey.url` (`valkey://host:6379/0`) or `valkey.existingSecret.name` (key `valkey-url`) for URLs with credentials.

Behind a gateway, set `limiter.trustedProxies` to the source CIDRs SearXNG actually sees (proxy pods or nodes). If it's wrong, all users share one client IP and get throttled together. Other limiter options are in [`values.yaml`](values.yaml).

With bundled Valkey, `networkPolicy.enabled` (default `true`) only lets SearXNG and Valkey replicas reach port 6379; add other clients via `networkPolicy.extraIngress`.

## Persistence

The favicon cache at `/var/cache/searxng` is an `emptyDir` by default and rebuilds itself; set `persistence.enabled=true` to keep it.

## Links

- Chart source: https://github.com/m11s-io/helm-charts
- Upstream: https://github.com/searxng/searxng
- Docs: https://docs.searxng.org
