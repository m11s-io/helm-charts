# comfyui Helm Chart

[![Docker Pulls](https://img.shields.io/docker/pulls/m11s/comfyui.svg)](https://hub.docker.com/r/m11s/comfyui/)

[ComfyUI](https://github.com/comfyanonymous/ComfyUI) is a node-based visual AI engine for image, video, audio, and 3D generation. Upstream ships no container image, so this chart runs [m11s/comfyui](https://github.com/m11s-io/docker-images/tree/main/comfyui), built from source for CUDA (default, `-cuda` tags) or ROCm (`-rocm` tags). No community plugins are bundled; add them with `customNodes`.

The chart runs one GPU-bound replica with the `Recreate` strategy, so a single-GPU node never deadlocks on a rollout.

## Install

```bash
helm repo add m11s https://m11s-io.github.io/helm-charts
helm install comfyui m11s/comfyui -n comfyui --create-namespace -f values.yaml
```

GPU scheduling is cluster-specific and empty by default. A typical NVIDIA setup:

```yaml
runtimeClassName: nvidia   # only if your cluster needs it for GPU access
nodeSelector:
  workload.example.io/comfyui: "true"
tolerations:
  - key: nvidia.com/gpu
    operator: Exists
    effect: NoSchedule
resources:
  requests: { cpu: "2", memory: 6Gi, nvidia.com/gpu: "1" }
  limits: { memory: 10Gi, nvidia.com/gpu: "1" }
persistence:
  enabled: true
  size: 200Gi
```

## Key values

| Value | Default | Notes |
|---|---|---|
| `image.tag` | pinned `<appVersion>@sha256:…` | Tag, or tag plus digest. Empty uses `appVersion`. |
| `image.digest` | `""` | `sha256:…`; takes precedence over `image.tag` (also for the download Job). |
| `persistence.*` | disabled, 200Gi at `/app/models` | Models PVC; `existingClaim` reuses one. |
| `outputPersistence.*`, `userPersistence.*`, `inputPersistence.*`, `tempPersistence.*` | disabled | Optional PVCs for `/app/output`, `/app/user`, `/app/input`, `/app/temp`. Same fields as `persistence`. |
| `httpRoute.*` | disabled | Gateway API route; `parentRefs` required when enabled. |
| `hostUsers` | `null` | Set `false` to run in a user namespace (needs runtime support). |

See [`values.yaml`](values.yaml) for everything else.

## Downloading models

`modelDownload.enabled=true` creates a Job that runs `hf download` into the models PVC (requires `persistence.enabled`). Every entry needs a 40-character commit `revision` and a `sha256`; `destination` is relative to `persistence.mountPath`.

```yaml
modelDownload:
  enabled: true
  prune: false   # true removes undeclared files in the listed model folders after success
  models:
    - destination: diffusion_models/example.safetensors
      repo: example-org/example-model
      revision: 0123456789abcdef0123456789abcdef01234567
      file: split_files/diffusion_models/example.safetensors
      sha256: 0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef
  # Optional, for gated/private repos or a proxy that requires its own token:
  huggingFaceToken:
    existingSecret: comfyui-hf-token
    key: token
  # Optional, Job-only environment (string values), e.g. a Hugging Face proxy:
  environment:
    HF_ENDPOINT: https://proxy.example.com/repository/huggingface
```

Completed Jobs are kept (`ttlSecondsAfterFinished: null`) so GitOps tools don't recreate them. Changing the model list, environment, image, or token Secret name produces a new Job; rotating the Secret's contents does not.

## Custom nodes

Plugins are cloned at pinned commits by an init container into an `emptyDir` virtual environment on every Pod start, so startup needs access to Git and package indexes.

```yaml
customNodes:
  enabled: true
  repositories:
    - name: ComfyUI-GGUF
      repository: https://github.com/city96/ComfyUI-GGUF.git
      revision: 6ea2651e7df66d7585f6ffee804b20e92fb38b8a
      requirements: requirements.txt          # omit if none
      expectedNodes: [UnetLoaderGGUF, CLIPLoaderGGUF]
```

- `revision` must be a full commit SHA. Requirements that conflict with packages already in the image stop startup.
- `install.py` and submodules are not run. Plugins that need extra OS libraries need a custom image.
- `expectedNodes` swaps the readiness action for a check that those classes appear in `/object_info` (probe timing is kept).
- Put installer proxy settings in `customNodes.environment` and credentials in `customNodes.envFrom`, not in URLs.
- Requires the m11s image layout (`/app/main.py`, `/app/custom_nodes`, `/opt/venv`).

## Comfy MCP sidecar

`comfyMcp.enabled=true` adds an [MCP](https://modelcontextprotocol.io) sidecar serving Streamable HTTP at `/mcp` on its own Service (port 8080). It talks to ComfyUI over the Pod loopback and needs no GPU. `comfyMcp.httpRoute.enabled=true` exposes it through Gateway API.

## AMD ROCm

Start from [`ci/rocm-values.yaml`](ci/rocm-values.yaml): it sets `image.repository: m11s/comfyui` with a pinned `image.tag: "<version>-rocm@sha256:…"`, requests `amd.com/gpu`, and leaves `runtimeClassName` empty. Adapt its node selector and toleration, then:

```bash
helm upgrade --install comfyui-amd m11s/comfyui -n comfyui-amd --create-namespace -f rocm-values.yaml
```

Don't carry over NVIDIA runtime classes or GPU requests. If AMD device nodes need extra groups, set `podSecurityContext.supplementalGroups`. Image CI checks packaging and CPU startup only; verify a real workflow on your GPU.

## Gotchas

- Don't set `PYTORCH_CUDA_ALLOC_CONF` in `environment`; it crashes the current CUDA image at import.
- The startup probe allows ~5 minutes for model loading before liveness checks start.

## Links

- Chart source: https://github.com/m11s-io/helm-charts
- Image source: https://github.com/m11s-io/docker-images/tree/main/comfyui
- Upstream: https://github.com/comfyanonymous/ComfyUI
