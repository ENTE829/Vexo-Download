# VEXO — Núcleo de Descarga

Descargador de videos de **YouTube**, **Instagram**, **TikTok**, **Snapchat** y
**Twitch** mediante URL, con interfaz web moderna. Frontend en HTML/CSS/JS puro y
backend en Node/Express que utiliza
[`yt-dlp`](https://github.com/yt-dlp/yt-dlp) como motor de descarga.

![status](https://img.shields.io/badge/VEXO-v1.0-39ff14?style=flat-square)

---

## ✨ Características

- 🎬 Descarga de **video (MP4)** con selector de calidad: Máxima / 1080p / 720p / 480p / 360p.
- 🎵 Descarga de **audio (MP3)** de alta calidad.
- 🔎 **Vista previa** del video (miniatura, título, autor y duración) antes de descargar.
- 📊 **Progreso en tiempo real** vía Server-Sent Events (barra, velocidad y ETA).
- 🗂️ **Historial** persistente de descargas (sobrevive a reinicios).
- 🟢 Interfaz **Matrix / neón** fiel al diseño de VEXO.

---

## 🧩 Requisitos

| Herramienta | Versión | Para qué |
|-------------|---------|----------|
| Node.js     | ≥ 18    | Servidor web / API |
| Python      | ≥ 3.8   | Ejecutar `yt-dlp` |
| yt-dlp      | reciente| Motor de descarga (YouTube, IG, TikTok…) |
| ffmpeg      | reciente| Unir video + audio y convertir a MP3 |

Instalar `yt-dlp` (si no lo tienes):

```bash
python -m pip install -U yt-dlp
```

`ffmpeg` debe estar en el `PATH`, o indica su ruta en el archivo `.env`.

---

## 🚀 Instalación y arranque

```bash
# 1) Dependencias de Node
npm install

# 2) Motor de descarga (yt-dlp)
python -m pip install -U yt-dlp

# 3) ffmpeg moderno en /bin  (NO viene en el repo por su tamaño ~84MB)
python -m pip install imageio-ffmpeg
#   Windows (PowerShell):
#   Copy-Item (python -c "import imageio_ffmpeg;print(imageio_ffmpeg.get_ffmpeg_exe())") bin\ffmpeg.exe
#   macOS / Linux:
#   mkdir -p bin && cp "$(python -c 'import imageio_ffmpeg;print(imageio_ffmpeg.get_ffmpeg_exe())')" bin/ffmpeg
# (Alternativa: instala ffmpeg en el PATH del sistema o define FFMPEG_PATH en .env)

# 4) (Opcional) Configuración
copy .env.example .env      # Windows
# cp .env.example .env      # macOS / Linux

# 5) Arrancar
npm start
```

> **ffmpeg es obligatorio**: yt-dlp lo usa para unir video+audio y convertir a
> H.264/MP3. VEXO detecta automáticamente `bin/ffmpeg(.exe)`; si no existe, usa el
> del PATH. Evita el ffmpeg viejo del sistema (builds < 2020 fallan con MP3/AV1).

Abre **http://127.0.0.1:3000** en tu navegador.

Para desarrollo con recarga automática:

```bash
npm run dev
```

---

## ⚙️ Configuración (`.env`)

| Variable         | Por defecto | Descripción |
|------------------|-------------|-------------|
| `PORT`           | `3000`      | Puerto del servidor |
| `HOST`           | `127.0.0.1` | `0.0.0.0` para exponer en la red local |
| `PYTHON_BIN`     | `python`    | Binario de Python con yt-dlp |
| `FFMPEG_PATH`    | *(vacío)*   | Ruta a ffmpeg (si no está en el PATH) |
| `DOWNLOAD_DIR`   | `downloads` | Carpeta de descargas |
| `MAX_CONCURRENT` | `2`         | Descargas simultáneas |

---

## 🗺️ Estructura del proyecto

```
Hydra Vex/
├── server/                     # Backend (Node/Express)
│   ├── config/                 # Configuración central
│   ├── controllers/            # Controladores HTTP
│   ├── middleware/             # Manejo de errores / 404
│   ├── routes/                 # Definición de la API REST
│   ├── services/               # yt-dlp, gestor de cola y store
│   ├── utils/                  # Logger, validadores, formato
│   └── index.js                # Punto de entrada
├── public/                     # Frontend (HTML/CSS/JS)
│   ├── css/                    # variables · matrix · style
│   ├── js/                     # matrix · api · ui · app
│   └── index.html
├── downloads/                  # Archivos descargados (auto)
├── data/                       # Historial persistente (auto)
├── .env.example
└── package.json
```

---

## 🔌 API REST

| Método | Ruta | Descripción |
|--------|------|-------------|
| `POST` | `/api/info` | Metadatos de una URL |
| `POST` | `/api/download` | Encola una descarga |
| `GET`  | `/api/downloads` | Historial completo |
| `GET`  | `/api/downloads/:id` | Estado de una descarga |
| `GET`  | `/api/downloads/:id/events` | Progreso en vivo (SSE) |
| `GET`  | `/api/downloads/:id/file` | Descarga el archivo al navegador |
| `POST` | `/api/downloads/:id/cancel` | Cancela una descarga |
| `DELETE` | `/api/downloads/:id` | Elimina del historial (`?file=1` borra el archivo) |

---

## ⚠️ Aviso legal

VEXO es una herramienta para uso **personal**. Descarga únicamente contenido del que
tengas derechos o que la plataforma permita descargar. Respeta los Términos de
Servicio de YouTube, Instagram, TikTok, Snapchat y Twitch, así como las
leyes de derechos de autor de tu país. El autor no se hace responsable del uso indebido.

---

## 🛠️ Solución de problemas

- **"yt-dlp no responde"** → instálalo: `python -m pip install -U yt-dlp`.
- **Instagram pide login** → algunos contenidos privados requieren cookies; consulta
  la [guía de cookies de yt-dlp](https://github.com/yt-dlp/yt-dlp/wiki/FAQ#how-do-i-pass-cookies-to-yt-dlp).
- **Error al unir formatos** → verifica que `ffmpeg` esté instalado y en el `PATH`.
- **Descarga lenta o falla** → actualiza yt-dlp; las plataformas cambian a menudo.
