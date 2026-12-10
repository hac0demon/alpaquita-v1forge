#!/bin/sh
set -eu

# ==============================================================================
# serve-repo.sh
# Serve the x86-64-v1 Alpaquita repository over HTTP and display client setup
# instructions for the AMD E-350 and Intel Atom 330 systems.
# ==============================================================================

PORT=${PORT:-8080}
REPO_ROOT=${REPO_ROOT:-/home/main/alpaquita-legacy-repo}
PUBKEY=${PUBKEY:-/home/main/.abuild/main-6a4df669.rsa.pub}

if [ ! -d "$REPO_ROOT" ]; then
    echo "Error: repository directory $REPO_ROOT does not exist." >&2
    exit 1
fi

# Ensure public key is symlinked/copied in repo root for client download
if [ -f "$PUBKEY" ]; then
    cp -u "$PUBKEY" "$REPO_ROOT/" 2>/dev/null || cp "$PUBKEY" "$REPO_ROOT/"
    pubkey_name=$(basename "$PUBKEY")
fi

# Determine IP address to display
LAN_IP=$(ip -4 route get 1.1.1.1 2>/dev/null | awk '{print $7}' || hostname -I | awk '{print $1}')

echo "======================================================================"
echo " Alpaquita x86-64-v1 Package Repository Server"
echo "======================================================================"
echo "Serving:  $REPO_ROOT"
echo "Port:     $PORT"
echo "LAN URL:  http://${LAN_IP}:${PORT}/"
echo ""
echo "----------------------------------------------------------------------"
echo " INSTRUCTIONS FOR TARGET MACHINES (AMD E-350 / Intel Atom 330):"
echo "----------------------------------------------------------------------"
echo ""
echo "1. On the installed Alpaquita system, download and trust the repository key:"
echo "   wget http://${LAN_IP}:${PORT}/${pubkey_name} -O /etc/apk/keys/${pubkey_name}"
echo ""
echo "2. Configure /etc/apk/repositories on the target system:"
echo "   cat << 'EOF' > /etc/apk/repositories"
echo "http://${LAN_IP}:${PORT}/core"
echo "http://${LAN_IP}:${PORT}/universe"
echo "http://${LAN_IP}:${PORT}/portable"
echo "EOF"
echo ""
echo "3. Update package index and upgrade packages:"
echo "   apk update"
echo "   apk upgrade"
echo ""
echo "----------------------------------------------------------------------"
echo "Starting HTTP server... Press Ctrl+C to stop."
echo "======================================================================"

cd "$REPO_ROOT"
exec python3 -m http.server "$PORT"
