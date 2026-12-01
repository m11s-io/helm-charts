# decap-cms Helm Chart

[![Docker Pulls](https://img.shields.io/docker/pulls/m11s/decap-cms.svg)](https://hub.docker.com/r/m11s/decap-cms/)

Runs the [m11s/decap-cms](https://github.com/m11s-io/docker-images) image: one [Decap CMS](https://decapcms.org) instance per tenant, each served under its own path prefix (`/<slug>/`) and backed by a GitLab repository. Optionally adds an S3/MinIO upload proxy sidecar.

## Install

```bash
helm repo add m11s https://m11s-io.github.io/helm-charts
helm install decap-cms m11s/decap-cms -n decap-cms --create-namespace -f values.yaml
```

```yaml
tenants:
  - slug: site                      # served at /site/
    gitlabRepo: example/site
    gitlabBranch: main
    gitlabAppId: <gitlab-oauth-app-id>
    uploadUrl: https://cms.example.com/upload
    postsFolder: website/src/content/posts   # repo-root relative; default "posts"
    publishMode: editorial_workflow          # optional; default is direct publish

httpRoute:
  enabled: true
  parentRefs:
    - name: public
      namespace: gateway
  hostnames: [cms.example.com]
```

The chart writes `tenants` to a ConfigMap as `tenants.json`; the image generates each tenant's `config.yml` at startup. To manage tenants outside Helm, set **one** of:

- `existingTenantsConfigMap`: ConfigMap with a `tenants.json` key.
- `existingTenantsPersistentVolumeClaim`: PVC with `tenants.json` at its root.

## S3 uploads

`uploadProxy.enabled=true` adds the [s3-upload-proxy](https://github.com/m11s-io/docker-images) sidecar, proxied under `/upload/` on the same host.

```yaml
uploadProxy:
  enabled: true
  existingSecret: decap-s3          # keys: access_key, secret_key
  s3:
    endpoint: https://s3.example.com
    bucket: media
    publicUrl: https://s3.example.com/media   # base URL written into content
```

## Links

- Chart source: https://github.com/m11s-io/helm-charts
- Image source: https://github.com/m11s-io/docker-images
- Upstream: https://github.com/decaporg/decap-cms
