# dub Helm Chart

[![Docker Pulls](https://img.shields.io/docker/pulls/m11s/dub.svg)](https://hub.docker.com/r/m11s/dub/)

[Dub](https://dub.co) is an open-source link management platform: short links, analytics, and team workspaces. This chart runs the `m11s/dub` image. See the upstream [self-hosting guide](https://dub.co/docs/self-hosting) for what each external service is used for.

## Install

```bash
helm repo add m11s https://m11s-io.github.io/helm-charts
helm install dub m11s/dub -n dub --create-namespace -f values.yaml
```

Minimal values (all Secrets are created by you; key names are configurable under each `existingSecret`):

```yaml
dub:
  appUrl: https://dub.example.com     # required
  # appDomain / shortDomain default to the appUrl host

auth:
  existingSecret:
    name: dub-auth      # required; keys: nextauth-secret, encryption-key, cron-secret

db:
  existingSecret:
    name: dub-db        # required; key database-url = MySQL connection string

redis:
  upstash:
    restUrl: https://your-instance.upstash.io
    existingSecret:
      name: dub-redis   # key: upstash-redis-token
```

## Redis without Upstash

Dub speaks the Upstash REST API. To use a plain Redis, enable the `redis-http-proxy` sidecar instead of `redis.upstash`:

```yaml
redis:
  srh:
    enabled: true
    connectionString: redis://redis.cache.svc:6379
    existingSecret:
      name: dub-srh     # key: srh-token
```

## Optional services

Each is off until its Secret name (or host) is set. Defaults for keys are in [`values.yaml`](values.yaml).

| Feature | Values |
|---|---|
| Background jobs (webhooks, bulk imports, cron) | `qstash.url`, `qstash.existingSecret.*` |
| Email | `email.resend.existingSecret.*` or `email.smtp.*` |
| S3-compatible storage | `storage.endpoint`, `storage.baseUrl`, `storage.publicBucket`, `storage.privateBucket`, `storage.existingSecret.*` |
| Analytics | `tinybird.apiUrl`, `tinybird.existingSecret.*` |
| PlanetScale HTTP driver | `db.existingSecret.planetscaleUrlKey` |
| Gateway API route | `httpRoute.enabled`, `httpRoute.parentRefs`, `httpRoute.hostnames` |
| NetworkPolicy | `networkPolicy.enabled`, plus gateway/database namespaces |

Arbitrary extra environment goes in `env`, `extraEnv`, or `extraEnvFrom`.

## Links

- Chart source: https://github.com/m11s-io/helm-charts
- Upstream: https://github.com/dubinc/dub
