# openclaw-docker

Docker image for OpenClaw with reproducible, security-conscious defaults.

## Security and reproducibility principles

- Do not bake API keys or secrets into the image with `ENV`.
- Do not write `openclaw.json` inside image layers.
- Keep `/home/node/.openclaw` as runtime-mounted data.
- Do not create stub binaries for missing tools.
- Pin tool versions instead of using `@latest`.

## Runtime configuration

Provide config and secrets at runtime, for example by mounting host config:

```bash
docker run --rm \
	-v "$PWD/.openclaw:/home/node/.openclaw" \
	--env-file .env \
	ghcr.io/openclaw/openclaw:v2026.5.3-1
```

In production, prefer a secrets manager or orchestrator-managed secrets.

## Image size tuning

The base OpenClaw image already carries a large runtime footprint. In this repo, the biggest extra layers are usually:

- `ffmpeg` from apt
- `@steipete/summarize` from npm

You can build slimmer variants by disabling optional components with build args:

```bash
docker build \
	--build-arg INSTALL_FFMPEG=false \
	--build-arg INSTALL_SUMMARIZE=false \
	--build-arg INSTALL_CLAWHUB=false \
	-t latest-slim .
```

Defaults are `true`, so the existing behavior is unchanged unless you set these args.

## Runtime manifest workflow

The file `runtime-manifest.yaml` is the source of truth for enabled skills and required binaries.

- Update `runtime-manifest.yaml` when enabling/disabling a skill or changing binary requirements.
- Rebuild the image only when this manifest changes.
- After each image update, run:

```bash
openclaw security audit --deep
```
