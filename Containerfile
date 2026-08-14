FROM fedora:latest

ARG HOST_UID=1000
ARG HOST_GID=1000

RUN dnf -y install \
        ca-certificates \
        curl \
        git \
        openssh-clients \
    && dnf clean all \
    && rm -rf /var/cache/dnf

# Install OpenCode using its official installer.
RUN curl -fsSL https://opencode.ai/install | bash \
    && cp /root/.opencode/bin/opencode /usr/local/bin/opencode \
    && chmod 0755 /usr/local/bin/opencode

# Create a user matching the host user, so files created in the mounted
# directory do not become owned by root.
RUN groupadd --gid "${HOST_GID}" opencode \
    && useradd \
        --uid "${HOST_UID}" \
        --gid "${HOST_GID}" \
        --create-home \
        --shell /bin/bash \
        opencode \
    && mkdir -p \
        /home/opencode/.local/share/opencode \
        /home/opencode/.config/opencode \
    && chown -R "${HOST_UID}:${HOST_GID}" /home/opencode

ENV HOME=/home/opencode
ENV PATH="/usr/local/bin:${PATH}"

USER opencode
WORKDIR /workspace

ENTRYPOINT ["opencode"]
