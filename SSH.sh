#!/usr/bin/env bash
set -e

echo "🚀 Configurando Tailscale SSH en Codespaces..."

# 1. Instalar Tailscale solo si no existe
if ! command -v tailscale &> /dev/null; then
    echo "📦 Descargando e instalando Tailscale..."
    curl -fsSL https://tailscale.com | sh
else
    echo "✅ Tailscale ya está instalado."
fi

# 2. Limpiar procesos previos y sockets residuales
echo "🧹 Limpiando procesos anteriores..."
sudo pkill tailscaled 2>/dev/null || true
sudo rm -f /var/run/tailscale/tailscaled.sock

# 3. Iniciar tailscaled en segundo plano (modo contenedor)
echo "⚙️ Iniciando servicio tailscaled..."
sudo nohup tailscaled --tun=userspace-networking --socks5-server=localhost:1055 > /tmp/tailscaled.log 2>&1 &
sleep 3

# 4. Conectar y habilitar SSH
echo "🔑 Conectando a la red de Tailscale..."
sudo tailscale up --ssh

# 5. Mostrar IP final
echo ""
echo "🎉 ¡Listo! Conéctate desde iSH ejecutando:"
echo "ssh codespace@$(tailscale ip -4)"
