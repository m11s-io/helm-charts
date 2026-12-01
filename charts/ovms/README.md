# ovms Helm Chart

[![Docker Pulls](https://img.shields.io/docker/pulls/openvino/model_server.svg)](https://hub.docker.com/r/openvino/model_server/)

Runs [OpenVINO Model Server](https://github.com/openvinotoolkit/model_server) (OVMS) for one model per release. The model is pulled from Hugging Face at startup and cached on a PVC.

## Install

```bash
helm repo add m11s https://m11s-io.github.io/helm-charts
helm install qwen3-reranker m11s/ovms -n rerank --create-namespace \
  --set model.source=OpenVINO/Qwen3-Reranker-0.6B-seq-cls-fp16-ov \
  --set model.task=rerank
```

`model.source` has no default; rendering fails without it.

## Key values

| Value | Default | Notes |
|---|---|---|
| `model.source` | required | Hugging Face repo id, or a path inside the model repository |
| `model.name` | `model.source` | Name clients send in requests |
| `model.task` | `rerank` | Selects the endpoint (below); other OVMS tasks pass through |
| `model.device` | `CPU` | OpenVINO target: `CPU`, `GPU` (Intel iGPU/Arc), `NPU`, `AUTO`/`MULTI`/`HETERO`. No NVIDIA/CUDA support. |
| `runtime.extraArgs` | `[]` | Extra OVMS CLI args, e.g. `["--max_num_seqs", "64"]` |
| `persistence.size` | `2Gi` | Model cache; `enabled: false` re-downloads on every restart |

| `model.task` | Endpoint |
|---|---|
| `rerank` | `POST /v3/rerank` |
| `embeddings` | `POST /v3/embeddings` |
| `text_generation` | `POST /v3/chat/completions`, `POST /v3/completions` |

The Service listens on port 8000. Health checks use `/v2/health/ready` and `/v2/health/live`.

## Gotchas

- The startup probe allows 30 minutes, since a cold start downloads the model first.
- `GPU`/`NPU` devices need the matching device-plugin resource in `resources` (for example `gpu.intel.com/i915: 1`) and suitable `nodeSelector`.
- OVMS does not apply a model's prompt template. Instruction-tuned rerankers such as Qwen3-Reranker expect one; [jina-proxy](https://github.com/m11s-io/jina-proxy) provides a Jina-compatible adapter that adds it.

## Links

- Chart source: https://github.com/m11s-io/helm-charts
- Upstream: https://github.com/openvinotoolkit/model_server
- Prebuilt models: https://huggingface.co/OpenVINO
