# 03. Registro de Aplicaciones Nuevas y Add-ons Nativos

Para dotar al televisor de todas las funcionalidades solicitadas sin sobrecargar los 2 GB de memoria RAM, se han integrado y compilado desde código fuente las siguientes aplicaciones y módulos:

---

## 1. Clientes Multimedia UGREEN NAS y Jellyfin

### Diagnóstico y Solución de la App Oficial UGREEN NAS TV (`com.ugreen.nasprotv`)

#### 1. Causa del Cierre Forzado Inicial
Al arrancar la aplicación, el sistema abortaba con:
```
java.lang.UnsatisfiedLinkError: dlopen failed: library "libmmkv.so" not found
at java.lang.System.loadLibrary(System.java:1664)
at com.tencent.mmkv.MMKV.H(SourceFile:9)
at com.ugreen.nasprotv.openprovider.VideoRecordContentProvider.onCreate(SourceFile:14)
```
* **Causa técnica real:** En la instalación original se había descargado únicamente el archivo `base.apk` independiente. Al ser una aplicación distribuida como Android App Bundle (AAB/XAPK), el APK base carece por completo de la carpeta `lib/` (pesaba sólo 47 MB), dejando al sistema operativo sin las bibliotecas nativas C++ compiladas por Ugreen.

#### 2. Corrección e Instalación de Paquetes Divididos (Split APKs)
1. Se descargó el paquete completo oficial **UGREEN NAS TV v1.21.0** (XAPK de ~90 MB).
2. Se extrajeron los módulos divididos específicos para la arquitectura del televisor:
   * `com.ugreen.nasprotv.apk` (código base DEX y recursos)
   * `config.armeabi_v7a.apk` (bibliotecas nativas de 32 bits: `libmmkv.so`, `libnasplayer.so`, `libpgJniTunnel.so`, `libugagentsdk.so`, `libcrashlytics.so`, etc.)
   * `config.es.apk` (traducciones y cadenas en español)
   * `config.en.apk` (cadenas de respaldo en inglés)
   * `config.xhdpi.apk` (gráficos y carátulas para resolución de televisión)
3. Se instalaron simultáneamente en el sistema mediante el gestor múltiple de Android:
   ```bash
   adb install-multiple -r com.ugreen.nasprotv.apk config.armeabi_v7a.apk config.es.apk config.en.apk config.xhdpi.apk
   ```
4. **Resultado Verificado:** `primaryCpuAbi=armeabi-v7a` asignado con éxito. La aplicación arranca de forma instantánea a 60 fps, presentando la pantalla de bienvenida y el código QR de inicio de sesión o acceso mediante cuenta local (IP del NAS).

---

### Cliente Alternativo: Jellyfin Android TV Oficial (`org.jellyfin.androidtv`)
* **Paquete:** `org.jellyfin.androidtv` (Versión Leanback v0.19.10)
* **Integración con tu NAS Ugreen:** Jellyfin se conecta directamente a la instancia de servidor Jellyfin que corre en tu NAS Ugreen (ya sea mediante IP local, nombre de host o a través de Tailscale).
* **Ventajas:**
  1. Reproducción directa con ExoPlayer de vídeos 4K HDR, Dolby Vision, H.264, HEVC y subtítulos integrados sin saturar el NAS.
  2. Totalmente complementario con la app oficial de UGREEN NAS: ambas aplicaciones conviven en el **Nivel 1** (las dos primeras casillas debajo del dock principal).

---

## 2. Servidor AirPlay Nativo (Apple Screen Mirroring & Audio)
* **Paquete:** `io.github.jqssun.airplay`
* **Versión instalada:** `0.0.36` (Open Source GPLv3, motor nativo UxPlay / JNI)
* **Propósito:** Permite que cualquier dispositivo Apple (iPhone, iPad, Mac) detecte el Xiaomi Smart TV a través del menú de duplicación de pantalla (AirPlay) y envíe audio/vídeo de alta fidelidad (decodificación hardware H.264/HEVC y AAC-ELD/ALAC).
* **Seguridad:** 100% de código abierto, sin anuncios ni telemetría comercial.

---

## 3. Conectividad y Navegación
* **Tailscale (`com.tailscale.ipn`):** Red VPN privada mesh para conectar la tele a tu ecosistema local y a tu NAS Ugreen desde cualquier red Wi-Fi o punto de acceso móvil sin abrir puertos.
* **TV Bro (`com.phlox.tvwebbrowser`):** Navegador web ultra ligero y rápido optimizado para cruceta D-Pad con bloqueador integrado.
* **Xiaomi TV+ (`com.mitv.tvhome.mitvplus`):** Canales de televisión en directo gratuitos garantizados y protegidos contra desinstalación.

---

## 4. Catálogo de 13 Add-ons Nativos de CleanYourTV (Module Cards)
Todos los add-ons han sido compilados desde el código fuente del repositorio con JDK 17 y Android SDK 34, integrándose como tarjetas modulares ("Module Cards") en la cuadrícula del launcher:

1.  **Capacity Stats (`com.lionlev.tv.capacity`):**
    *   Monitor de almacenamiento interno en tiempo real con barra de capacidad y porcentaje libre.
2.  **Headphones (`io.github.maxhayim.headphones`):**
    *   Gestor de auriculares Bluetooth con cambio rápido de salida de audio y control de volumen seguro.
3.  **Brightness (`io.github.maxhayim.brightness`):**
    *   Control deslizante rápido de brillo del panel directamente desde la interfaz.
4.  **Sleep Timer (`io.github.luyzfernando08.sleeptimer`):**
    *   Temporizador de apagado automático programable (15, 30, 60, 90 o 120 minutos).
5.  **Scoreboard (`com.poppy.scoreboard`):**
    *   Marcador y widget de eventos deportivos personalizable.
6.  **Remote Access (`io.github.maxhayim.remoteaccess`):**
    *   Control de acceso remoto, estado de ADB y credenciales de conexión segura.
7.  **Bluetooth Connect (`com.gathin.btconnect`):**
    *   Emparejamiento y reconexión inmediata de mandos y dispositivos Bluetooth favoritos.
8.  **AirPlay Status (`io.github.maxhayim.airplaystatus`):**
    *   Monitor mDNS que muestra cómo ven los iPhone y Mac a este televisor y el estado de la transmisión.
9.  **Sources / Entradas (`io.github.maxhayim.sources`):**
    *   Selector directo de entradas HDMI y canales de televisión con acceso rápido.
10. **Ad Blocking (`io.github.maxhayim.adblocking`):**
    *   Tarjeta informativa con métricas del estado del bloqueo de anuncios y telemetría.
11. **News Screensaver (`com.gathin.newsdream`):**
    *   Salvapantallas inteligente de noticias de España configurado con 5 fuentes RSS en español (*El País*, *El Mundo*, *RTVE*, *20 Minutos*, *elDiario.es*).
12. **Bluetooth Toggle (`io.github.justinnewman.bluetoothtoggle`):**
    *   Interruptor rápido para encender o apagar el controlador Bluetooth del televisor en un clic.
13. **TV Inspector (`io.github.shaharukhs.tvinspector`):**
    *   Herramienta de diagnóstico de hardware, resolución de pantalla, tasa de refresco, códecs soportados y temperatura del SoC.
