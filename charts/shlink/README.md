# shlink Helm Chart

[![Docker Pulls](https://img.shields.io/docker/pulls/shlinkio/shlink.svg)](https://hub.docker.com/r/shlinkio/shlink/)

[Shlink](https://shlink.io) is a self-hosted URL shortener with a REST API. This chart runs the official `shlinkio/shlink` image and can optionally deploy the [Shlink Web Client](https://github.com/shlinkio/shlink-web-client).

## Install

```bash
helm repo add m11s https://m11s-io.github.io/helm-charts
helm install shlink m11s/shlink -n shlink --create-namespace \
  --set shlink.defaultDomain=s.example.com \
  --set geolite.skipDownload=true
```

`shlink.defaultDomain` is required. For geolocation, drop `skipDownload` and set `geolite.existingSecret.name` to a Secret with a MaxMind license key (key `geolite-license-key`).

## Database

SQLite is the default and lives on the `data` PVC at `/etc/shlink/data` (1Gi). That PVC also holds the GeoLite database and runtime files, and is annotated `helm.sh/resource-policy: keep`, so it survives `helm uninstall`.

For an external database:

```yaml
db:
  driver: postgres        # or mysql, mssql
  host: postgres.db.svc
  user: shlink
  existingSecret:
    name: shlink-db       # key: db-password
```

## Common options

| Feature | Values |
|---|---|
| Seed an API key on first start | `initialApiKey.existingSecret.name` (key `initial-api-key`) |
| Redis cache/locks | `redis.enabled`, `redis.servers`, `redis.existingSecret.*` |
| Real-time updates | `mercure.publicHubUrl`, `mercure.existingSecret.*` |
| Async messaging | `rabbitmq.*` |
| Matomo tracking | `matomo.*` |
| Redirect `/` and 404s | `redirects.baseUrl`, `redirects.regular404`, `redirects.invalidShortUrl` |
| Real client IPs behind a proxy | `shlink.trustedProxies` |
| Gateway API route | `httpRoute.enabled`, `httpRoute.parentRefs`, `httpRoute.hostnames` |

Tracking, short-URL, and CORS options are documented in [`values.yaml`](values.yaml).

## Web client

```yaml
webClient:
  enabled: true
  serverUrl: https://s.example.com        # API URL as the browser sees it; required
  existingSecret:
    name: shlink-api-key                  # optional; preconfigures the API key (key: initial-api-key)
  httpRoute:
    enabled: true
    parentRefs: [{ name: gateway, namespace: gateway }]
    hostnames: [shlink-admin.example.com]
```

The web client's image runs nginx as root by default (`webClient.securityContext: {}`). If you preconfigure the API key, anyone who can reach the web client can use it, so restrict access.

## Links

- Chart source: https://github.com/m11s-io/helm-charts
- Upstream: https://github.com/shlinkio/shlink
- Docs: https://shlink.io/documentation/
