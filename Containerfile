# STAGE 1: Download utility custom
# Verify layer cache performance on GHCR build-cache tag
FROM ghcr.io/ublue-os/base-main:latest@sha256:e7b80277353fe74b101d8adc8d6ef273494081f544f60c4828b71829f3448d7e AS builder

ARG GITHUB_TOKEN=""

# renovate: datasource=github-releases depName=andrespalumbo311/bolina
ARG BOLINA_DAEMON_TAG="daemon-latest"
# renovate: datasource=github-releases depName=andrespalumbo311/bolina
ARG NIRI_TABLET_TAG="niri-tablet-latest"

# renovate: datasource=github-releases depName=starship/starship
ARG STARSHIP_VERSION="v1.28.0"
# renovate: datasource=github-releases depName=topgrade-rs/topgrade
ARG TOPGRADE_VERSION="v18.0.0"
# renovate: datasource=github-releases depName=ublue-os/uupd
ARG UUPD_VERSION="v1.5.10"
# renovate: datasource=github-releases depName=trifectatechfoundation/sudo-rs
ARG SUDO_RS_VERSION="v0.2.16"
# renovate: datasource=github-releases depName=uutils/coreutils
ARG COREUTILS_VERSION="0.13.0"
# renovate: datasource=github-releases depName=uutils/findutils
ARG FINDUTILS_VERSION="0.11.0"
# renovate: datasource=github-releases depName=feschber/lan-mouse
ARG LAN_MOUSE_VERSION="v0.12.0"
# renovate: datasource=github-releases depName=Foxboron/ssh-tpm-agent
ARG SSH_TPM_AGENT_VERSION="v0.9.0"
# renovate: datasource=github-releases depName=ryanoasis/nerd-fonts
ARG NERD_FONTS_VERSION="v3.5.1"
ARG BASS_COMMIT="79b62958ecf4e87334f24d6743e5766475bcf4d0"
ARG BASS_SHA="4d45341cad4e7e9734a5928cc60da9de64499301643a4988cfd7f518c0c42e54"

# Download e verifica utility (Starship, Topgrade, uupd, sudo-rs, coreutils, lan-mouse, bass, nerd-fonts)
RUN mkdir -p /tmp/verify /tmp/bin && \
    gh_curl() { \
        if [ -n "$GITHUB_TOKEN" ]; then \
            curl -fsSL -H "Authorization: Bearer $GITHUB_TOKEN" "$@"; \
        else \
            curl -fsSL "$@"; \
        fi; \
    } && \
    # Starship
    STARSHIP_ASSETS=$(gh_curl https://api.github.com/repos/starship/starship/releases/tags/${STARSHIP_VERSION}) && \
    STARSHIP_URL=$(echo "$STARSHIP_ASSETS" | jq -r '.assets[] | select(.name == "starship-x86_64-unknown-linux-musl.tar.gz") | .browser_download_url') && \
    STARSHIP_SHA=$(echo "$STARSHIP_ASSETS" | jq -r '.assets[] | select(.name == "starship-x86_64-unknown-linux-musl.tar.gz") | .digest' | cut -d: -f2) && \
    curl -fsSL "$STARSHIP_URL" -o /tmp/verify/starship.tar.gz && \
    echo "$STARSHIP_SHA  /tmp/verify/starship.tar.gz" | sha256sum --check && \
    tar -xz -C /tmp/bin -f /tmp/verify/starship.tar.gz starship && \
    # Topgrade
    TOPGRADE_ASSETS=$(gh_curl https://api.github.com/repos/topgrade-rs/topgrade/releases/tags/${TOPGRADE_VERSION}) && \
    TOPGRADE_URL=$(echo "$TOPGRADE_ASSETS" | jq -r '.assets[] | select(.name | contains("x86_64-unknown-linux-musl.tar.gz")) | .browser_download_url') && \
    TOPGRADE_SHA=$(echo "$TOPGRADE_ASSETS" | jq -r '.assets[] | select(.name | contains("x86_64-unknown-linux-musl.tar.gz")) | .digest' | cut -d: -f2) && \
    curl -fsSL "$TOPGRADE_URL" -o /tmp/verify/topgrade.tar.gz && \
    echo "$TOPGRADE_SHA  /tmp/verify/topgrade.tar.gz" | sha256sum --check && \
    tar -xz -C /tmp/bin -f /tmp/verify/topgrade.tar.gz topgrade && \
    # uupd
    UUPD_ASSETS=$(gh_curl https://api.github.com/repos/ublue-os/uupd/releases/tags/${UUPD_VERSION}) && \
    UUPD_URL=$(echo "$UUPD_ASSETS" | jq -r '.assets[] | select(.name == "uupd_Linux_x86_64.tar.gz") | .browser_download_url') && \
    UUPD_SHA=$(echo "$UUPD_ASSETS" | jq -r '.assets[] | select(.name == "uupd_Linux_x86_64.tar.gz") | .digest' | cut -d: -f2) && \
    curl -fsSL "$UUPD_URL" -o /tmp/verify/uupd.tar.gz && \
    echo "$UUPD_SHA  /tmp/verify/uupd.tar.gz" | sha256sum --check && \
    tar -xz -C /tmp/bin -f /tmp/verify/uupd.tar.gz uupd && \
    # sudo-rs
    SUDO_RS_ASSETS=$(gh_curl https://api.github.com/repos/trifectatechfoundation/sudo-rs/releases/tags/${SUDO_RS_VERSION}) && \
    SUDO_RS_URL=$(echo "$SUDO_RS_ASSETS" | jq -r '.assets[] | select(.name | startswith("sudo-") and endswith(".tar.gz")) | .browser_download_url' | head -n 1) && \
    SUDO_RS_SHA=$(echo "$SUDO_RS_ASSETS" | jq -r '.assets[] | select(.name | startswith("sudo-") and endswith(".tar.gz")) | .digest' | cut -d: -f2 | head -n 1) && \
    curl -fsSL "$SUDO_RS_URL" -o /tmp/verify/sudo.tar.gz && \
    echo "$SUDO_RS_SHA  /tmp/verify/sudo.tar.gz" | sha256sum --check && \
    tar -xz -C /tmp/bin -f /tmp/verify/sudo.tar.gz --strip-components=1 && \
    # coreutils (uutils)
    COREUTILS_ASSETS=$(gh_curl https://api.github.com/repos/uutils/coreutils/releases/tags/${COREUTILS_VERSION}) && \
    COREUTILS_URL=$(echo "$COREUTILS_ASSETS" | jq -r '.assets[] | select(.name | contains("x86_64-unknown-linux-gnu.tar.gz")) | .browser_download_url') && \
    COREUTILS_SHA=$(echo "$COREUTILS_ASSETS" | jq -r '.assets[] | select(.name | contains("x86_64-unknown-linux-gnu.tar.gz")) | .digest' | cut -d: -f2) && \
    curl -fsSL "$COREUTILS_URL" -o /tmp/verify/coreutils.tar.gz && \
    echo "$COREUTILS_SHA  /tmp/verify/coreutils.tar.gz" | sha256sum --check && \
    tar -xz -C /tmp/bin -f /tmp/verify/coreutils.tar.gz --strip-components=1 && \
    # lan-mouse
    LAN_MOUSE_ASSETS=$(gh_curl https://api.github.com/repos/feschber/lan-mouse/releases/tags/${LAN_MOUSE_VERSION}) && \
    LAN_MOUSE_URL=$(echo "$LAN_MOUSE_ASSETS" | jq -r '.assets[] | select(.name == "lan-mouse-linux-x86_64") | .browser_download_url') && \
    LAN_MOUSE_SHA=$(echo "$LAN_MOUSE_ASSETS" | jq -r '.assets[] | select(.name == "lan-mouse-linux-x86_64") | .digest' | cut -d: -f2) && \
    curl -fsSL "$LAN_MOUSE_URL" -o /tmp/verify/lan-mouse && \
    echo "$LAN_MOUSE_SHA  /tmp/verify/lan-mouse" | sha256sum --check && \
    mv /tmp/verify/lan-mouse /tmp/bin/lan-mouse && \
    # ssh-tpm-agent
    SSH_TPM_ASSETS=$(gh_curl https://api.github.com/repos/Foxboron/ssh-tpm-agent/releases/tags/${SSH_TPM_AGENT_VERSION}) && \
    SSH_TPM_URL=$(echo "$SSH_TPM_ASSETS" | jq -r '.assets[] | select(.name | endswith("-linux-amd64.tar.gz")) | .browser_download_url') && \
    SSH_TPM_SHA=$(echo "$SSH_TPM_ASSETS" | jq -r '.assets[] | select(.name | endswith("-linux-amd64.tar.gz")) | .digest' | cut -d: -f2) && \
    curl -fsSL "$SSH_TPM_URL" -o /tmp/verify/ssh-tpm-agent.tar.gz && \
    echo "$SSH_TPM_SHA  /tmp/verify/ssh-tpm-agent.tar.gz" | sha256sum --check && \
    tar -xz -C /tmp/bin -f /tmp/verify/ssh-tpm-agent.tar.gz --strip-components=1 \
        ssh-tpm-agent/ssh-tpm-agent \
        ssh-tpm-agent/ssh-tpm-keygen \
        ssh-tpm-agent/ssh-tpm-add \
        ssh-tpm-agent/ssh-tpm-hostkeys && \
    # bolina-daemon
    BOLINA_DAEMON_ASSETS=$(gh_curl https://api.github.com/repos/andrespalumbo311/bolina/releases/tags/${BOLINA_DAEMON_TAG}) && \
    BOLINA_DAEMON_URL=$(echo "$BOLINA_DAEMON_ASSETS" | jq -r '.assets[] | select(.name == "bolina-daemon-x86_64.tar.gz") | .browser_download_url') && \
    BOLINA_DAEMON_SHA=$(echo "$BOLINA_DAEMON_ASSETS" | jq -r '.assets[] | select(.name == "bolina-daemon-x86_64.tar.gz") | .digest' | cut -d: -f2) && \
    curl -fsSL "$BOLINA_DAEMON_URL" -o /tmp/verify/bolina-daemon.tar.gz && \
    echo "$BOLINA_DAEMON_SHA  /tmp/verify/bolina-daemon.tar.gz" | sha256sum --check && \
    tar -xz -C /tmp/bin -f /tmp/verify/bolina-daemon.tar.gz bolina-daemon && \
    # niri-tablet
    NIRI_TABLET_ASSETS=$(gh_curl https://api.github.com/repos/andrespalumbo311/bolina/releases/tags/${NIRI_TABLET_TAG}) && \
    NIRI_TABLET_URL=$(echo "$NIRI_TABLET_ASSETS" | jq -r '.assets[] | select(.name == "niri-tablet-x86_64.tar.gz") | .browser_download_url') && \
    NIRI_TABLET_SHA=$(echo "$NIRI_TABLET_ASSETS" | jq -r '.assets[] | select(.name == "niri-tablet-x86_64.tar.gz") | .digest' | cut -d: -f2) && \
    curl -fsSL "$NIRI_TABLET_URL" -o /tmp/verify/niri-tablet.tar.gz && \
    echo "$NIRI_TABLET_SHA  /tmp/verify/niri-tablet.tar.gz" | sha256sum --check && \
    mkdir -p /tmp/niri-dist && \
    tar -xz -C /tmp/niri-dist -f /tmp/verify/niri-tablet.tar.gz && \
    # findutils (uutils)
    FINDUTILS_ASSETS=$(gh_curl https://api.github.com/repos/uutils/findutils/releases/tags/${FINDUTILS_VERSION}) && \
    FINDUTILS_URL=$(echo "$FINDUTILS_ASSETS" | jq -r '.assets[] | select(.name == "findutils-x86_64-unknown-linux-musl.tar.xz") | .browser_download_url') && \
    FINDUTILS_SHA=$(echo "$FINDUTILS_ASSETS" | jq -r '.assets[] | select(.name == "findutils-x86_64-unknown-linux-musl.tar.xz") | .digest' | cut -d: -f2) && \
    curl -fsSL "$FINDUTILS_URL" -o /tmp/verify/findutils.tar.xz && \
    echo "$FINDUTILS_SHA  /tmp/verify/findutils.tar.xz" | sha256sum --check && \
    tar -xf /tmp/verify/findutils.tar.xz -C /tmp/bin --strip-components=1 "findutils-x86_64-unknown-linux-musl/find" "findutils-x86_64-unknown-linux-musl/xargs" && \
    # bass (fish plugin)
    mkdir -p /tmp/fish && \
    curl -fsSL "https://github.com/edc/bass/archive/${BASS_COMMIT}.tar.gz" -o /tmp/verify/bass.tar.gz && \
    echo "${BASS_SHA}  /tmp/verify/bass.tar.gz" | sha256sum --check && \
    tar -xz -C /tmp/fish -f /tmp/verify/bass.tar.gz --strip-components=2 "bass-${BASS_COMMIT}/functions" && \
    # JetBrains Mono Nerd Font
    NERD_FONTS_ASSETS=$(gh_curl https://api.github.com/repos/ryanoasis/nerd-fonts/releases/tags/${NERD_FONTS_VERSION}) && \
    NERD_FONTS_URL=$(echo "$NERD_FONTS_ASSETS" | jq -r '.assets[] | select(.name == "JetBrainsMono.tar.xz") | .browser_download_url') && \
    NERD_FONTS_SHA=$(echo "$NERD_FONTS_ASSETS" | jq -r '.assets[] | select(.name == "JetBrainsMono.tar.xz") | .digest' | cut -d: -f2) && \
    curl -fsSL "$NERD_FONTS_URL" -o /tmp/verify/JetBrainsMono.tar.xz && \
    echo "$NERD_FONTS_SHA  /tmp/verify/JetBrainsMono.tar.xz" | sha256sum --check && \
    mkdir -p /tmp/fonts && \
    tar -xf /tmp/verify/JetBrainsMono.tar.xz -C /tmp/fonts && \
    chmod +x /tmp/bin/* && \
    mkdir -p /tmp/rootfs/usr/bin /tmp/rootfs/usr/share/fonts /tmp/rootfs/usr/share/fish/vendor_functions.d && \
    mv /tmp/bin/bolina-daemon /tmp/bin/starship /tmp/bin/topgrade /tmp/bin/uupd /tmp/bin/lan-mouse \
       /tmp/bin/ssh-tpm-agent /tmp/bin/ssh-tpm-keygen /tmp/bin/ssh-tpm-add /tmp/bin/ssh-tpm-hostkeys \
       /tmp/rootfs/usr/bin/ && \
    mv /tmp/bin/sudo /tmp/rootfs/usr/bin/sudo-rs && \
    mv /tmp/bin/visudo /tmp/rootfs/usr/bin/visudo-rs && \
    mv /tmp/bin/sudoedit /tmp/rootfs/usr/bin/sudoedit-rs && \
    mv /tmp/bin/coreutils /tmp/rootfs/usr/bin/uutils-coreutils && \
    mv /tmp/bin/find /tmp/rootfs/usr/bin/uutils-find && \
    mv /tmp/bin/xargs /tmp/rootfs/usr/bin/uutils-xargs && \
    mv /tmp/fonts /tmp/rootfs/usr/share/fonts/JetBrainsMono && \
    mv /tmp/fish/bass.fish /tmp/fish/__bass.py /tmp/rootfs/usr/share/fish/vendor_functions.d/ && \
    rm -rf /tmp/verify /tmp/bin /tmp/fish

# STAGE 2: Immagine Finale
FROM ghcr.io/ublue-os/base-main:latest@sha256:e7b80277353fe74b101d8adc8d6ef273494081f544f60c4828b71829f3448d7e

# Copia unica di tutti i binari, font e plugin dallo stage di build
COPY --from=builder /tmp/rootfs/ /

# Copia asset di build e configurazione nativa (con manifesto deterministico per bolina-etc-sync)
COPY build_files /tmp/build_files
COPY etc /tmp/bolina-etc
COPY usr /usr
RUN mkdir -p /usr/share/bolina && \
    (cd /tmp/bolina-etc && find . \( -type f -o -type l \) \
        ! -path './greetd/*' \
        ! -path './firewalld/*' \
        ! -path './vconsole.conf' \
        | sed 's|^\./||' | sort > /usr/share/bolina/etc-manifest.txt) && \
    cp -a /tmp/bolina-etc/. /etc/ && \
    rm -rf /tmp/bolina-etc

# STRATO 1: Repository COPR
RUN --mount=type=cache,dst=/var/cache --mount=type=cache,dst=/var/log \
    /tmp/build_files/01-copr.sh

# STRATO 2: Swap Kernel CachyOS
ARG KERNEL_EPOCH=1700000000
RUN --mount=type=cache,dst=/var/cache --mount=type=cache,dst=/var/log \
    SOURCE_DATE_EPOCH="${KERNEL_EPOCH}" /tmp/build_files/02-kernel.sh

# STRATO 3: Utilità CLI e System Tooling
RUN --mount=type=cache,dst=/var/cache --mount=type=cache,dst=/var/log \
    /tmp/build_files/03-cli-packages.sh

# STRATO 4: Ambiente Grafico, Wayland e Audio
RUN --mount=type=cache,dst=/var/cache --mount=type=cache,dst=/var/log \
    /tmp/build_files/04-desktop-packages.sh

# Sovrascrittura niri con build con patch touchscreen gesture + utility tablet
COPY --from=builder /tmp/niri-dist/ /usr/

# STRATO 5: Configurazione Servizi, Flatpak, os-release e Segregazione Utenti
# NOTA: ARG SHA_HEAD_SHORT dichiarata qui per non invalidare gli strati pesanti precedenti ad ogni commit
ARG SHA_HEAD_SHORT=unknown
RUN SHA_HEAD_SHORT="${SHA_HEAD_SHORT}" /tmp/build_files/05-system-config.sh && \
    rm -rf /tmp/build_files

### LINTING
RUN bootc container lint
