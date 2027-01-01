# 00. Fase 1 — Auditoría Comparativa: Xiaomi Smart TV vs. Fire TV Vega OS 2.1

Este documento compara punto por punto todo lo implementado en la **Xiaomi Smart TV (`MiTV-AFKR0`, Android TV 11)** frente a la realidad técnica verificada del **Amazon Fire TV Stick HD 2.ª Gen. (`AFTCL001`, Vega OS 2.1)**.

---

## 1. Diferencia Arquitectónica Fundamental

| Aspecto | Xiaomi Smart TV (`MiTV-AFKR0`) | Amazon Fire TV Stick HD (`AFTCL001`) |
|---|---|---|
| **Núcleo del SO** | Android TV 11 (AOSP, ART/Dalvik, Intent system, AccessibilityService) | **Vega OS 2.1** (Linux propietario + runtime React Native, sin capa Android) |
| **Formato de apps** | `.apk` / Split APKs (`adb install`) | `.vpkg` firmados con Vega SDK / tienda nativa Vega OS |
| **Interfaz de depuración** | ADB estándar (`adb shell`, `pm`, `settings`, `dumpsys`) | Vega CLI `1.4.10` / VDA (`vda shell`, `vpm`, `vlcm`, `vdcm`) |
| **Memoria RAM disponible** | 2.0 GB (~1.0 GB libre tras debloat) | **1.0 GB LPDDR4** (margen muy ajustado: exige evitar procesos extra) |

---

## 2. Tabla Comparativa de Capacidades (Qué es Replicable, Alternativo o Imposible)

| Capacidad en Xiaomi Smart TV | Estado en Vega OS 2.1 | Clasificación | Enfoque técnico viable más cercano |
|---|---|---|---|
| **Launcher CleanYourTV + Tema *Rick Liquid Glass* (`#F9ADBA`, dock de 4 apps)** | Home nativo `1.72.0.433302.0` firmado y bloqueado; no existen Intents `HOME` ni `AccessibilityService` | **Imposible sustituir Home del sistema** *(mitigación parcial)* | 1) Desactivar reproducción automática de vídeo/sonido y contenido destacado en Ajustes.<br>2) Bloquear dominios de banners/anuncios del Home vía **AdGuard Home** (`<ADGUARD_DNS_IP>`).<br>3) Fijar en las 4–6 primeras posiciones de la fila de apps: **Spotify, Netflix, Prime Video, YouTube** (+ Jellyfin/DIGI si están disponibles).<br>4) *Opcional tras Fase 2:* valorar una app `.vpkg` propia ("Rick Hub") si `vlcm`/`vpm` permite lanzar apps desde React Native. |
| **Salvapantallas *Rick DreamSaver* (50 % dim, reloj Outfit Light, anti-burn-in, Back)** | No existe `DreamService` Android ni reemplazo del salvapantallas de sistema | **Imposible replicar 1:1** *(alternativa limitada)* | Configurar fondo personal con **Amazon Photos** (si se desea estética personalizada) o ajustar temporizador corto de reposo / ahorro de energía para evitar anuncios en el salvapantallas. |
| **Debloat de 31 paquetes (`pm disable-user --user 0`)** | No existe `pm` ni paquetes Android; los componentes de sistema en Vega OS van firmados | **Muy restringido / Parcial** *(a verificar en Fase 2)* | En Fase 2 inspeccionaremos qué permisos reales conceden `vpm`, `vlcm` y `vdcm` dentro de `vda shell`. Todo lo que el SO no permita congelar localmente se neutraliza a nivel de red mediante **AdGuard Home DNS**. Además, desinstalar manualmente cualquier app de streaming no usada. |
| **AdGuard DNS Privado DoT (`dns.adguard-dns.com`)** | Vega OS no expone `private_dns_mode` de Android en Ajustes/CLI | **100 % Replicable mediante DNS local** | El Fire TV ya apunta a **`<ADGUARD_DNS_IP>` (AdGuard Home en tu NAS UGREEN)**. Aplicamos perfil de cliente específico + listas Smart TV/Fire TV + reglas [`adguard-firetv-vega.txt`](../dns/adguard-firetv-vega.txt) con allowlist segura. |
| **Congelación de actualizaciones OTA (`com.xiaomi.mitv.updateservice`)** | No se puede desactivar el actualizador firmado por comandos Android | **Replicable vía DNS** | Reglas Tier 2 opcionales en [`adguard-firetv-vega.txt`](../dns/adguard-firetv-vega.txt) para bloquear los dominios de descarga OTA de Amazon (`softwareupdates.amazon.com`, CloudFront/Akamai de actualizaciones). |
| **Apps principales del Dock: Spotify, Netflix, Prime Video, YouTube** | Plataformas Tier-1 soportadas en ecosistema Fire TV / Vega OS | **Replicable** *(confirmar inventario exacto en Fase 2)* | Prime Video viene integrado; Netflix, YouTube y Spotify se instalan desde la Appstore nativa de Vega OS y se fijan al inicio de la barra principal. |
| **Jellyfin Android TV + UGREEN NAS App** | No existen `.apk` ni Split APKs `armeabi-v7a` en Vega OS | **Requiere enfoque alternativo** | 1) Comprobar disponibilidad de cliente web o navegador nativo en Vega OS hacia `http://<ADGUARD_DNS_IP>:8096` (Jellyfin).<br>2) Evaluar proyectos comunitarios `.vpkg` nativos de Jellyfin para Vega OS compilables con tu Vega SDK `2.0.15159` en Arch Linux. |
| **DIGI TV (`ro.digionline.tv`)** | No hay APK Android de DIGI TV en Vega OS | **Requiere comprobación / alternativa** | Comprobar en la Appstore de Vega OS si existe app nativa de DIGI TV en España o si es accesible vía navegador; si no existe, no puede instalarse el APK de Android. |
| **Tailscale (`com.tailscale.ipn`)** | No existe cliente oficial de Tailscale para Vega OS | **No replicable en el stick** *(alternativa en LAN)* | En casa no hace falta porque el Fire TV y el NAS UGREEN están en la misma LAN (`192.168.1.0/24`). Para uso fuera de casa, el acceso remoto debe proveerlo el router/AP de viaje (ej. router GL.iNet con Tailscale), no el propio stick. |
| **AirPlay Server (`io.github.jqssun.airplay`) y TV Bro** | Imposible instalar APKs Android (`UxPlay JNI` o `TV Bro`) | **Imposible replicar con APKs** | Verificar en Fase 2 qué navegador oficial (Silk/WebView) y qué receptor de envío (*casting* nativo tipo YouTube/Spotify Connect) integra Vega OS. |
| **13 Add-ons nativos de CleanYourTV** | Son APKs Android acoplados al contrato de `com.gathin.tvhome` | **Imposible como Module Cards** | Las métricas técnicas (almacenamiento, procesos, estado de red) se consultan bajo demanda mediante `02_inspect_readonly.ps1` a través del puente VDA. |
| **Botón de Pánico (3 clics = liberar RAM)** | Sin `AccessibilityService` para capturar pulsaciones globales del mando | **Imposible en el mando** *(mitigación operativa)* | Con 1 GB de RAM, la clave preventiva es: instalar solo las 4–6 apps esenciales, desactivar reproducción automática y mantener 0 apps pesadas en segundo plano. |
| **Cierre de puerto de depuración (ADB / VDA off + verificación)** | VDA TCP/IP usa el mismo concepto de puerto `5555` en red local | **100 % Replicable y obligatorio** | Apagar TCP/IP y Modo Desarrollador en el menú oculto de Vega OS y validar cierre con [`05_verify_vda_closed.ps1`](../scripts/05_verify_vda_closed.ps1). |

---

## 3. Conclusión Estratégica para Igualar la Experiencia Xiaomi

Como en Vega OS 2.1 el launcher nativo y los paquetes de sistema están fuertemente sellados, **el 80 % de la limpieza y privacidad real se consigue combinando tres palancas**:
1. **AdGuard Home (`<ADGUARD_DNS_IP>`) como escudo principal** (elimina banners publicitarios del Home, telemetría de Amazon, métricas de apps y opcionalmente OTA, replicando el DNS de Xiaomi sin gastar 1 MB de RAM en el stick).
2. **Higiene interna agresiva en el Fire TV** (desactivar privacidad/telemetría, autoplay, notificaciones y dejar únicamente las apps del dock principal para proteger el 1 GB de RAM).
3. **Inspección real VDA (`vda shell`)** en la Fase 2 para confirmar exactamente qué utilidades (`vpm`, `vlcm`, `vdcm`) aceptan comandos seguros y reversibles.
