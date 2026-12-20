#!/usr/bin/env bash
set -euo pipefail

# ==========================================================
# StudioShorts Pro - Instalador para VPS
# Uso:
#   curl -fsSL https://raw.githubusercontent.com/angeldelon9-a11y/angeldeleon/main/instalar.sh | bash
#
# Variables opcionales:
#   STUDIOSHORTS_HTML_URL  -> URL directa al archivo studioshorts_pro_app.html
#   STUDIOSHORTS_DESTINO   -> Ruta exacta de destino del index.html
# ==========================================================

REPO_RAW_BASE="${STUDIOSHORTS_REPO_BASE:-https://raw.githubusercontent.com/angeldelon9-a11y/angeldeleon/main}"
URL_HTML="${STUDIOSHORTS_HTML_URL:-${REPO_RAW_BASE}/studioshorts_pro_app.html}"

# Detección automática de la ruta del panel instalado
if [ -n "${STUDIOSHORTS_DESTINO:-}" ]; then
  DESTINO="$STUDIOSHORTS_DESTINO"
elif [ -d "/opt/fabrica-youtube/panel" ]; then
  DESTINO="/opt/fabrica-youtube/panel/index.html"
elif [ -d "/opt/studioshorts/app/panel" ]; then
  DESTINO="/opt/studioshorts/app/panel/index.html"
elif [ -d "/opt/fabrica-youtube" ]; then
  DESTINO="/opt/fabrica-youtube/panel/index.html"
else
  DESTINO="/opt/studioshorts/app/panel/index.html"
fi

echo "==> Instalando StudioShorts Pro en: $DESTINO"
mkdir -p "$(dirname "$DESTINO")"

# Respaldo automático si ya existe un index.html
if [ -f "$DESTINO" ]; then
  BACKUP="${DESTINO}.bak.$(date +%F_%H%M%S)"
  cp -a "$DESTINO" "$BACKUP"
  echo "==> Respaldo creado en: $BACKUP"
fi

# Descargar el nuevo HTML
curl -fsSL "$URL_HTML" -o "$DESTINO"
chmod 644 "$DESTINO"

# Proteger claves.env si existe
for ENV_FILE in /opt/fabrica-youtube/datos/claves.env /opt/studioshorts/datos/claves.env; do
  if [ -f "$ENV_FILE" ]; then
    chmod 600 "$ENV_FILE"
  fi
done

# Recargar Nginx sin romper configuración actual
if command -v nginx >/dev/null 2>&1; then
  if nginx -t >/dev/null 2>&1; then
    systemctl reload nginx || true
    echo "==> Nginx recargado correctamente."
  else
    echo "AVISO: nginx -t devolvió error; revisa tu configuración con 'nginx -t'."
  fi
fi

# Reiniciar el servicio correspondiente si existe
if command -v fabrica >/dev/null 2>&1; then
  fabrica reiniciar || true
elif systemctl list-unit-files | grep -q '^studioshorts\.service'; then
  systemctl restart studioshorts || true
elif systemctl list-unit-files | grep -q '^fabrica-youtube\.service'; then
  systemctl restart fabrica-youtube || true
fi

echo "==> Listo: StudioShorts Pro instalado en $DESTINO"
echo "==> Abre tu dominio en el navegador y recarga con Ctrl+F5."
