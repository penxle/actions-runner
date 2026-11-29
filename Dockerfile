# 빌드 단계에서만 쓰는 Node(아래 Playwright OS 패키지 설치용). 바인드 마운트로만 쓰여 이미지에 남지 않는다.
FROM node:26-slim AS node

FROM ghcr.io/falcondev-oss/actions-runner:latest

RUN sudo apt-get update \
  && sudo apt-get install -y --no-install-recommends libatomic1 zstd build-essential pkg-config libssl-dev just gh unzip curl ca-certificates \
  && sudo rm -rf /var/lib/apt/lists/*

RUN ARCH="$(uname -m)" \
  && case "$ARCH" in \
       x86_64) AWS_ARCH="x86_64" ;; \
       aarch64|arm64) AWS_ARCH="aarch64" ;; \
       *) echo "Unsupported architecture: $ARCH" >&2; exit 1 ;; \
     esac \
  && curl -fsSL "https://awscli.amazonaws.com/awscli-exe-linux-${AWS_ARCH}.zip" -o /tmp/awscliv2.zip \
  && unzip -q /tmp/awscliv2.zip -d /tmp \
  && sudo /tmp/aws/install \
  && rm -rf /tmp/awscliv2.zip /tmp/aws

# typie idea 브랜치의 브라우저 모드 테스트(Chromium + WebKit)가 쓰는 OS 패키지 — CI마다 `playwright install --with-deps`로 설치하던 것(약 49초).
# 판은 typie의 playwright 카탈로그 판과 맞춘다.
ARG PLAYWRIGHT_VERSION=1.65.1
RUN --mount=type=bind,from=node,source=/usr/local,target=/opt/node \
  PATH="/opt/node/bin:$PATH" npm_config_cache=/tmp/npm-cache npx -y "playwright@${PLAYWRIGHT_VERSION}" install-deps chromium webkit \
  && sudo rm -rf /var/lib/apt/lists/* /tmp/npm-cache
