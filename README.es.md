# SnapClip

> [English](README.md) | **Español**

Utilidad nativa y ligera de barra de menú para macOS inspirada en el flujo rápido de **ShareX** en Windows: **arrastras para capturar una región → se guarda automáticamente en una carpeta `AAAA/MM` → se copia al instante al portapapeles**.

Escrita en Swift puro, sin dependencias externas. Binario universal (**Apple Silicon + Intel**), ~800 KB, localizada en **inglés** y **español**.

![macOS 13+](https://img.shields.io/badge/macOS-13%2B-14595e?style=flat-square)
![Binario Universal](https://img.shields.io/badge/Arch-arm64%20%2B%20x86__64-14595e?style=flat-square)
![Licencia: MIT](https://img.shields.io/badge/License-MIT-green?style=flat-square)

---

## ¿Por qué SnapClip?

En macOS, `⌘⇧4` guarda en disco *o* `⌃⌘⇧4` copia al portapapeles, pero nunca ambas cosas a la vez ni organizadas por año y mes. Si vienes de usar **ShareX** en Windows, SnapClip trae exactamente ese mismo flujo a macOS, de forma nativa, gratuita y sin consumo innecesario de recursos.

## Características

- **Guarda y copia simultáneamente** — Cada captura de región se guarda en disco y se copia inmediatamente al portapapeles (`PNG` + `TIFF`) para que puedas pegar con `⌘V` en cualquier app (WhatsApp, Slack, Notion, Figma, correo, navegadores).
- **Organización automática `AAAA/MM`** — Las capturas se guardan dinámicamente según el año y mes actual (por ejemplo `~/Pictures/Capturas/2026/12/Captura_2026-12-14_17-15-02.png`).
- **Atajo global configurable** — Por defecto usa **`⌥⇧4`** (deja intacto el `⌘⇧4` nativo de macOS) e incluye un grabador interactivo en el menú para asignar la combinación que prefieras.
- **Discreta en la barra de menú** — Vive en la barra superior sin ocupar espacio en el Dock (`LSUIElement`), con acciones rápidas para volver a copiar o mostrar la última captura en Finder, abrir la carpeta del mes actual, cambiar la carpeta base, alternar formato `PNG`/`JPG`, silenciar el sonido y **Abrir al iniciar sesión**.
- **Cancelación limpia** — Presiona `Esc` para cancelar sin crear archivos vacíos ni tocar tu portapapeles. Presiona `Espacio` durante la selección para capturar una ventana completa.
- **Nativa y bilingüe** — Se adapta automáticamente al idioma de macOS (**español** o **inglés**).

---

## Instalación

### Opción 1: Descargar la app compilada (Recomendado)
1. Descarga `SnapClip-1.0.0-universal.zip` desde la sección de [Releases](https://github.com/gabotonatiu/SnapClip/releases).
2. Descomprime y arrastra **`SnapClip.app`** a tu carpeta **`/Applications`**.
3. Ábrela (la primera vez, al estar firmada localmente sin certificado pago de Apple Developer, haz clic derecho → **Abrir** o autorízala en **Configuración del Sistema → Privacidad y seguridad**).
4. En tu primera captura (`⌥⇧4`), macOS te pedirá permiso de **Grabación de pantalla**; actívalo para SnapClip y vuelve a abrirla.
5. *(Opcional)* Activa **Abrir al iniciar sesión** desde el icono de SnapClip en la barra de menú.

### Opción 2: Compilar desde el código fuente
Requiere macOS 13 o superior y las herramientas de línea de comandos de Xcode (`xcode-select --install`).

```zsh
git clone https://github.com/gabotonatiu/SnapClip.git
cd SnapClip
./build.sh
```

El binario universal se generará en `build/SnapClip.app`.

---

## Sincronización entre dispositivos Apple

Si quieres acceder a tus capturas desde tu iPhone, iPad u otras Macs, haz clic en el icono de SnapClip → **Cambiar carpeta base…** y selecciona una carpeta dentro de **iCloud Drive**. SnapClip seguirá creando las subcarpetas `AAAA/MM/` automáticamente allí.

---

## Contribuir

¡Las contribuciones, traducciones, reportes de errores y mejoras son bienvenidas! Consulta [CONTRIBUTING.md](CONTRIBUTING.md) para comenzar.

## Licencia

Distribuido bajo la [Licencia MIT](LICENSE): completamente libre y gratuita para usar, modificar y compartir.
