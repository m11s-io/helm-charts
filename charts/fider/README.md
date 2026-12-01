# fider Helm Chart

[![Docker Pulls](https://img.shields.io/docker/pulls/getfider/fider.svg)](https://hub.docker.com/r/getfider/fider/)

[Fider](https://fider.io) is a self-hosted feedback board for collecting and voting on feature requests. This chart runs the official `getfider/fider` image against an external PostgreSQL.

## Install

```bash
helm repo add m11s https://m11s-io.github.io/helm-charts
helm install fider m11s/fider -n fider --create-namespace -f values.yaml
```

Minimal values (Secrets are created by you):

```yaml
fider:
  baseURL: https://feedback.example.com
  existingSecret:
    name: fider-auth        # key: jwt-secret
db:
  existingSecret:
    name: fider-db          # key: database-url, e.g. postgres://user:pass@host:5432/fider?sslmode=disable
email:
  noreply: noreply@example.com
  smtp:
    enabled: true
    host: smtp.example.com
    existingSecret:
      enabled: true
      name: fider-smtp      # keys: username, password
```

Email can instead use `email.mailgun.*` or `email.awsses.*`; OAuth login uses `oauth.{google,github,facebook}.existingSecret.*`. Key names and other options are in [`values.yaml`](values.yaml).

## Uploads

`blobStorage.type` is `sql` (in Postgres, default), `s3`, or `fs`. For `s3`, set `blobStorage.s3.bucket`, `endpointURL`, `region`, and `existingSecret.name`. The chart mounts no volume for `fs`, so prefer `sql` or `s3`.

## Multi-tenant mode

With `fider.hostMode: multi`, one instance serves many boards, each matched by `Host` header: `<slug>.<hostDomain>` or a custom domain stored on the tenant. `fider.hostDomain` is required and `baseURL` is ignored; the chart sets `BASE_URL` to `https://login.<hostDomain>` and adds that hostname to the HTTPRoute automatically.

```yaml
fider:
  hostMode: multi
  hostDomain: feedback.example.com

httpRoute:
  enabled: true
  parentRefs:
    - name: gateway
      namespace: gateway
  hostnames:
    - "*.feedback.example.com"
    - feedback.customer.example   # custom-domain tenant
```

The chart creates only the HTTPRoute, not a Gateway. A Gateway in another namespace must allow routes from Fider's namespace (`allowedRoutes`).

## Links

- Chart source: https://github.com/m11s-io/helm-charts
- Upstream: https://github.com/getfider/fider
