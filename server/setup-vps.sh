#!/usr/bin/env bash
# setup-vps.sh — configuración inicial de un VPS Ubuntu/Debian
# Uso: sudo bash setup-vps.sh

# para ejecutar
# curl -o setup-vps.sh https://genarogg.github.io/media/server/setup-vps.sh
# sudo bash setup-vps.sh

set -euo pipefail

if [ "$EUID" -ne 0 ]; then
  echo "Ejecuta este script con sudo: sudo bash $0"
  exit 1
fi

export DEBIAN_FRONTEND=noninteractive

echo "==> Actualizando el sistema"
apt update
apt upgrade -y

echo "==> Instalando paquetes"
apt install -y htop ufw fail2ban unattended-upgrades

echo "==> Configurando actualizaciones automáticas"
cat > /etc/apt/apt.conf.d/20auto-upgrades <<'EOF'
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Unattended-Upgrade "1";
EOF

echo "==> Activando fail2ban"
systemctl enable --now fail2ban

echo "==> Configurando el firewall (UFW)"
ufw default deny incoming
ufw default allow outgoing
# Permitir SSH ANTES de activar el firewall, o te quedas fuera
ufw allow OpenSSH || ufw allow 22/tcp
ufw allow 80/tcp
ufw allow 443/tcp
# Descomenta el puerto del panel que vayas a usar (ciérralo cuando tenga dominio con HTTPS)
# ufw allow 8000/tcp   # Coolify
# ufw allow 3000/tcp   # Dokploy
ufw --force enable
ufw status verbose

echo "==> Zona horaria y sincronización de hora"
timedatectl set-timezone America/Caracas
timedatectl set-ntp true
timedatectl status

echo "==> Listo"