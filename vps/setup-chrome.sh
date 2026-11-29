#!/usr/bin/env bash
# Instala um Google Chrome sempre ligado na VPS, acessível pelo navegador (KasmVNC),
# com perfil persistente, para a newsletter Fora da Bolha Tech Jobs publicar sozinha.
set -euo pipefail
if ! command -v docker >/dev/null; then
  curl -fsSL https://get.docker.com | sh
fi
mkdir -p /opt/chrome-newsletter/profile
chown -R 1000:1000 /opt/chrome-newsletter/profile
SENHA_FILE=/opt/chrome-newsletter/senha.txt
if [ ! -f "$SENHA_FILE" ]; then
  tr -dc 'A-Za-z0-9' </dev/urandom | head -c 20 > "$SENHA_FILE"; chmod 600 "$SENHA_FILE"
fi
docker rm -f chrome-newsletter >/dev/null 2>&1 || true
docker run -d --name chrome-newsletter --restart unless-stopped \
  --shm-size=2g -p 6901:6901 \
  -e VNC_PW="$(cat $SENHA_FILE)" \
  -e TZ=America/Sao_Paulo \
  -e LAUNCH_URL=https://www.linkedin.com/ \
  -v /opt/chrome-newsletter/profile:/home/kasm-user \
  kasmweb/chrome:1.16.0
IP=$(curl -fsS https://api.ipify.org || hostname -I | awk '{print $1}')
echo
echo "Pronto. Abra https://$IP:6901 (aceite o aviso de certificado)"
echo "Usuário: kasm_user"
echo "Senha: $(cat $SENHA_FILE)"
