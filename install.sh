podman build \
  --tag localhost/opencode-fedora:latest \
  --build-arg HOST_UID="$(id -u)" \
  --build-arg HOST_GID="$(id -g)" \
  .

mkdir -p ~/.local/share/opencode-podman
cd ~/.local/share/opencode-podman

mkdir -p ~/.local/bin

cat > ~/.local/bin/opencode-podman <<'EOF'
#!/usr/bin/env bash
set -euo pipefail

IMAGE="localhost/opencode-fedora:latest"
PROJECT_DIR="${PWD}"

exec podman run \
    --rm \
    --interactive \
    --tty \
    --userns=keep-id \
    --workdir=/workspace \
    --volume "${PROJECT_DIR}:/workspace:Z" \
    --volume opencode-data:/home/opencode/.local/share/opencode:Z \
    --volume opencode-config:/home/opencode/.config/opencode:Z \
    "${IMAGE}" \
    "$@"
EOF

chmod +x ~/.local/bin/opencode-podman

echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc

echo "opencode-podman installed! Restart your bash session or run 'source ~/.bashrc'!" 
