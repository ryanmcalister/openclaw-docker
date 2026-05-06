FROM golang:1.24 AS go-tools

# Build Go-based tools with a modern toolchain that supports the module go directive.
RUN set -eux; \
    GOBIN=/go/bin go install github.com/Hyaxia/blogwatcher/cmd/blogwatcher@latest; \
    if ! GOBIN=/go/bin go install github.com/Hyaxia/xurl/cmd/xurl@latest; then \
        echo "github.com/Hyaxia/xurl is unavailable without GitHub auth; using public xurl fallback"; \
        GOBIN=/go/bin go install mvdan.cc/xurls/v2/cmd/xurls@latest; \
        mv /go/bin/xurls /go/bin/xurl; \
    fi

FROM ghcr.io/openclaw/openclaw:v2026.5.3-1

# Install system-level binaries required by your skills
USER root

# 1. Install standard system tools
RUN apt-get update && apt-get install -y \
    ffmpeg \
    gh \
    jq \
    ripgrep \
    tmux \
    curl \
    git \
    && rm -rf /var/lib/apt/lists/*

# 2. Install Skill-Specific Binaries
# Install 'summarize' via npm
RUN npm install -g @steipete/summarize

# Install 'blogwatcher' and 'xurl' via Go (built in the go-tools stage)
COPY --from=go-tools /go/bin/blogwatcher /usr/local/bin/blogwatcher
COPY --from=go-tools /go/bin/xurl /usr/local/bin/xurl

# 3. Enable ClawHub for remaining community bins
# ClawHub can download many "anyBins" automatically once it is installed.
RUN npm install -g clawhub

# 4. Add placeholders for gated env/config keys and Linux skill bins not installed above.
# Replace these placeholders with real credentials and real CLIs as needed.
ENV GOOGLE_PLACES_API_KEY=placeholder \
        OPENAI_API_KEY=placeholder \
        ELEVENLABS_API_KEY=placeholder \
        SHERPA_ONNX_RUNTIME_DIR=/opt/sherpa-onnx/runtime \
        SHERPA_ONNX_MODEL_DIR=/opt/sherpa-onnx/model

RUN set -eux; \
        mkdir -p /home/node/.openclaw; \
        printf '%s\n' \
        '{' \
        '  "channels": {' \
        '    "discord": { "token": "placeholder" },' \
        '    "slack": { "enabled": true }' \
        '  },' \
        '  "plugins": {' \
        '    "entries": {' \
        '      "voice-call": { "enabled": true }' \
        '    }' \
        '  }' \
        '}' \
        > /home/node/.openclaw/openclaw.json

RUN set -eux; \
        for bin in \
                blu \
                camsnap \
                claude \
                codex \
                codexbar \
                eightctl \
                gemini \
                gifgrep \
                gog \
                goplaces \
                himalaya \
                mcporter \
                nano-pdf \
                obsidian-cli \
                opencode \
                openhue \
                pi \
                sag \
                songsee \
                sonos \
                spotify_player \
                spogo \
                wacli \
                whisper; do \
                if ! command -v "$bin" >/dev/null 2>&1; then \
                        printf '#!/bin/sh\necho "Stub: %s is not installed in this image. Install the real CLI before using this skill." >&2\nexit 1\n' "$bin" > "/usr/local/bin/$bin"; \
                        chmod +x "/usr/local/bin/$bin"; \
                fi; \
        done; \
        chown -R node:node /home/node/.openclaw

USER node
