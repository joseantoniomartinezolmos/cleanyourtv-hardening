# 00. Diagnóstico Inicial y Plan de Proyecto

**Dispositivo:** Xiaomi Smart TV (Serie A2 / P1E)  
**Identificador interno:** `MiTV-AFKR0`  
**Placa / Chipset:** `jaws` / `Amlogic sc2` (Quad-core ARM)  
**Sistema Operativo:** Android TV 11 (API Level 30)  
**Compilación:** `RTT0.211222.001.725 release-keys`  
**Memoria RAM:** 2.0 GB (Total: 2,038,112 kB / Disponible inicial: ~745 MB)  
**Pantalla:** 1920x1080 @ 320 DPI  
**Launcher de fábrica:** `com.google.android.apps.tv.launcherx` (Google TV)  
**Fecha de inicio:** Noviembre 2026  

---

## 1. Objetivos del Proyecto

1. **Rendimiento y Limpieza (Debloat):**
   - Eliminar completamente la telemetría, publicidad intrusiva y servicios pesados de Xiaomi (PatchWall, recopilación de datos, tiendas de terceros).
   - Eliminar recomendaciones invasivas y procesos en segundo plano de Google TV Launcher.
   - Congelar el servicio de actualización de Xiaomi (`com.xiaomi.mitv.updateservice`) para garantizar que el sistema permanezca estable sin sobreescrituras no deseadas.
   - Liberar memoria RAM y ciclos de CPU para mejorar la agilidad de la televisión.

2. **Personalización Visual (Estilo Apple TV "Rick Liquid Glass"):**
   - Desplegar el launcher nativo ultraligero de CleanYourTV.
   - Fondo de pantalla personalizado (`rick_wallpaper.jpg`).
   - Efecto translúcido de "Liquid Glass" en el Dock y elementos superiores.
   - Dock principal anclado abajo con exactamente 4 aplicaciones en orden estricto:
     1. Spotify
     2. Netflix
     3. Prime Video
     4. YouTube
   - Cuadrícula de 4 columnas desplegable verticalmente hacia arriba para el resto de apps.
   - Salvapantallas oscuro con la hora y fecha elegantes basado en el mismo arte.
   - Encendido directo a Home/Salvapantallas sin recordar entradas residuales de HDMI.

3. **Nuevas Funcionalidades:**
   - **Tailscale:** Conectividad Mesh VPN para acceso remoto seguro.
   - **Ugreen NAS:** Acceso directo a almacenamiento multimedia centralizado.
   - **TV Bro:** Navegador web open-source ultra-ligero y adaptado a mando a distancia.
   - **AdBlock vía DNS Privado:** `dns.adguard-dns.com` configurado a nivel de sistema Android, operativo automáticamente en cualquier red Wi-Fi o zona Wi-Fi móvil (hotspot tethering).

---

## 2. Inventario de Aplicaciones Acordadas

### Aplicaciones Conservadas
| Nombre | Nombre del Paquete | Propósito |
|---|---|---|
| **Spotify** | `com.spotify.tv.android` | Música en streaming |
| **Netflix** | `com.netflix.ninja` | Cine y series |
| **Prime Video** | `com.amazon.amazonvideo.livingroom` | Cine y series |
| **YouTube** | `com.google.android.youtube.tv` | Vídeo en streaming |
| **Xiaomi TV+** | `com.mitv.tvhome.mitvplus` | Canales lineales gratuitos en streaming |

### Componentes Críticos del Sistema (Protegidos)
- `com.droidlogic` y variantes: Control de imagen, entradas HDMI, escalador y panel Amlogic.
- `mitv.service`: Servicio base de integración de hardware Xiaomi TV.
- `com.mi.bluetooth`: Conexión y protocolo del mando a distancia Bluetooth.
- `com.google.android.inputmethod.latin`: Teclado en pantalla (Gboard TV).
- `com.android.systemui`, `com.android.tv.settings`, `com.android.vending`: Núcleo Android TV y Play Store.

### Aplicaciones y Bloatware a Desactivar
- **Xiaomi Bloatware:** `com.mitv.tvhome.atv` (PatchWall), `com.miui.tv.analytics`, `com.xiaomi.statistic`, `com.xm.webcontent`, `com.xiaomo.tv.milegal`, `com.xiaomi.android.tvsetup.partnercustomizer`, `android.autoinstalls.config.xioami.mibox3`, `com.xiaomi.tvqs.overseas`, `com.mitv.tvhome.michannel`, `com.mitv.tvhome.oemtab`, `com.xiaomi.mitv.mediaexplorer`, `com.mitv.videoplayer`, `com.mitv.gallery`, `com.xiaomi.mimusic2`, `com.xiaomi.mitv.smartshare`, `com.xiaomi.wfdsinkhelperservice`, `com.xiaomi.mitv.updateservice`.
- **Google Bloatware:** `com.google.android.apps.tv.launcherx`, `com.google.android.youtube.tvmusic`, `com.google.android.videos`, `com.google.android.katniss`, `com.google.android.play.games`, `com.google.android.feedback`.
- **Apps de Usuario No Seleccionadas:** Movistar Plus+, Max, Kodi, RTVE Play, Atresplayer, Disney+, Downloader.
