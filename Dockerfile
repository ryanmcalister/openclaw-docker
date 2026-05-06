FROM golang:1.24 AS go-tools

# Build Go-based tools with a modern toolchain that supports the module go directive.
RUN set -eux; \
        GOBIN=/go/bin go install github.com/Hyaxia/blogwatcher/cmd/blogwatcher@v0.0.3; \
        GOBIN=/go/bin go install mvdan.cc/xurls/v2/cmd/xurls@v2.6.0; \
        mv /go/bin/xurls /go/bin/xurl

FROM ghcr.io/openclaw/openclaw:2026.5.3-1

ARG INSTALL_FFMPEG=true
ARG INSTALL_SUMMARIZE=true
ARG INSTALL_CLAWHUB=true

# Install system-level binaries required by your skills
USER root

# 1. Install standard system tools
RUN set -eux; \
    pkgs='gh jq ripgrep tmux curl git'; \
    if [ "$INSTALL_FFMPEG" = "true" ]; then pkgs="$pkgs ffmpeg"; fi; \
    apt-get update; \
    apt-get install -y --no-install-recommends $pkgs; \
    rm -rf /var/lib/apt/lists/*

# 2. Install Skill-Specific Binaries
# Install 'summarize' via npm
RUN if [ "$INSTALL_SUMMARIZE" = "true" ]; then npm install -g @steipete/summarize@0.14.1; fi \
    && npm cache clean --force

# Install 'blogwatcher' and 'xurl' via Go (built in the go-tools stage)
COPY --from=go-tools /go/bin/blogwatcher /usr/local/bin/blogwatcher
COPY --from=go-tools /go/bin/xurl /usr/local/bin/xurl

# 3. Enable ClawHub for remaining community bins
# ClawHub can download many "anyBins" automatically once it is installed.
RUN if [ "$INSTALL_CLAWHUB" = "true" ]; then npm install -g clawhub@0.12.3; fi \
    && npm cache clean --force

USER node
