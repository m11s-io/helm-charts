# whoami Helm Chart

[![Docker Pulls](https://img.shields.io/docker/pulls/traefik/whoami.svg)](https://hub.docker.com/r/traefik/whoami/)

[whoami](https://github.com/traefik/whoami) is a tiny HTTP server that echoes host and request details. Use it to test routing, gateways, and load balancing.

## Install

```bash
helm repo add m11s https://m11s-io.github.io/helm-charts
helm install whoami m11s/whoami -n whoami --create-namespace
```

```yaml
replicaCount: 3
whoami:
  name: my-app          # printed in responses; `verbose: true` adds request bodies
httpRoute:
  enabled: true
  parentRefs:
    - name: gateway
      namespace: gateway
  hostnames: [whoami.example.com]
```

## Endpoints

| Path | Returns |
|---|---|
| `/` | Hostname, IPs, and the full request |
| `/api` | The same as JSON |
| `/health` | 200 by default; `POST` a status code to change it |
| `/data?size=1&unit=MB` | Payload of the requested size |
| `/bench` | Minimal response |
| `/echo` | WebSocket echo |

## Gotcha

The chart's liveness and readiness probes use `/health`, so changing its status code (for example `curl -X POST -d 503 http://whoami.<namespace>/health`) takes that pod out of the Service and then restarts it. That is handy for failover tests, but it isn't a stable state.

## Links

- Chart source: https://github.com/m11s-io/helm-charts
- Upstream: https://github.com/traefik/whoami
