# ==========================================================
#  VEXO — Imagen para Render (Node + Python + yt-dlp + ffmpeg)
#  Render corre en Linux; esta imagen trae todo lo que el
#  backend necesita para descargar y convertir videos.
# ==========================================================
FROM node:20-bookworm-slim

# Herramientas del sistema:
#   - python3 + pip  → para ejecutar yt-dlp
#   - ffmpeg         → merge de video/audio y reconversión a H.264
RUN apt-get update && apt-get install -y --no-install-recommends \
      python3 \
      python3-pip \
      ffmpeg \
      ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# yt-dlp + dependencias recomendadas. El extra [default] incluye curl_cffi,
# que habilita la "impersonation" (imitar la huella TLS de un navegador real),
# necesaria para TikTok y útil para YouTube. Se invoca como `python3 -m yt_dlp`.
RUN pip3 install --no-cache-dir --break-system-packages -U "yt-dlp[default]"

# Motor de JavaScript (Deno) para que yt-dlp resuelva los retos de YouTube
# (nsig). Sin esto, con cookies + IP de servidor YouTube responde
# "Requested format is not available". yt-dlp detecta deno desde el PATH.
COPY --from=denoland/deno:bin /deno /usr/local/bin/deno

WORKDIR /app

# Dependencias de Node primero (aprovecha la caché de capas de Docker).
COPY package*.json ./
RUN npm ci --omit=dev

# Resto de la app (server/ y public/).
COPY . .

# Config del contenedor:
#   HOST=0.0.0.0     → escucha en todas las interfaces (obligatorio en Render)
#   PYTHON_BIN=python3 → en Debian el binario es python3, no python
#   PORT lo inyecta Render automáticamente; el server ya lo lee.
ENV NODE_ENV=production \
    HOST=0.0.0.0 \
    PYTHON_BIN=python3

EXPOSE 3000

CMD ["node", "server/index.js"]
