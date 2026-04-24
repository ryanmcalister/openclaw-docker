FROM ghcr.io/openclaw/openclaw:latest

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
    golang-go \
    && rm -rf /var/lib/apt/lists/*

# 2. Install Skill-Specific Binaries
# Install 'summarize' via npm
RUN npm install -g @steipete/summarize

# Install 'blogwatcher' and 'xurl' via Go
RUN GOBIN=/usr/local/bin go install github.com/Hyaxia/blogwatcher/cmd/blogwatcher@latest \
    && GOBIN=/usr/local/bin go install github.com/Hyaxia/xurl/cmd/xurl@latest

# 3. Enable ClawHub for remaining community bins
# ClawHub can download many "anyBins" automatically once it is installed.
RUN npm install -g clawhub

USER node
