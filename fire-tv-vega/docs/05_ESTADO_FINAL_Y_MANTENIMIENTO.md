# 05. Estado Final, Comparativa y Mantenimiento — Fire TV Vega OS 2.1

**Dispositivo:** Amazon Fire TV Stick HD (2.ª Gen., `AFTCL001`)  
**Sistema Operativo:** Vega OS 2.1 (`OS 2.1 TV Ship/535`, compilación `2802010053520`, Home `1.72.0.433302.0`)  
**Puente de ejecución:** `PC Windows → Tailscale SSH → Arch Linux (Vega CLI 1.4.10 / SDK 2.0.15159) → VDA (<FIRETV_IP>:5555)`

---

## 1. Estado Técnico Observado y Límites Reales de Plataforma

| Métrica / Capacidad | Estado Inicial | Estado Final Verificado | Realidad Técnica en Vega OS 2.1 |
|---|---|---|---|
| **Desinstalación remota (`vega device uninstall-app`)** | 116 paquetes | **RTVE Play** (`com.rtve.androidtv`) y **Mitele** (`tv.accedo.mitele_xdk`) **desinstaladas** (`...success`) | Vega OS sí permite desinstalar apps `Third Party` por CLI; bloquea apps preinstaladas de Amazon (`com.amazon.music.kepler` → `error (No permission for operation )`). |
| **Desactivación de sistema (`vpm disable`)** | No probada aún | `error (No permission for operation )` | La shell `app_user` dentro de `minijail` **no tiene permiso** para desactivar servicios de telemetría ni de sistema. |
| **Interfaz estilo Xiaomi (*Rick Liquid Glass*)** | Solo Home nativo de Amazon | **Instalada y probada en vivo:** `com.cleanyourtv.rickglasshub` (**Rick Glass Hub**, `.vpkg` `armv7` `294,159 B`) | No puede sustituir el botón Home físico del sistema (`com.amazon.smplighthouse.launcher.main`), pero queda instalada como app nativa sin anuncios con `wallpaper.jpg`, `#F9ADBA`, dock, DreamSaver al 50% y NAS. |
| **Cliente NAS / Jellyfin** | Sin cliente Jellyfin | **Instalada y probada en vivo:** `com.cleanyourtv.jellyfinnas` (**Jellyfin NAS**, `.vpkg` `armv7` `76,117 B`) | Permite configurar la IP del NAS (`http://IP:8096`), dejarlo pendiente (*"Configurar más adelante"*) o reproducir contenido multimedia directo desde Jellyfin Web UI. |
| **Bloqueo de anuncios, telemetría y OTA** | Fuga en `/etc/resolv.conf` (`192.168.1.1` + 2 DNS IPv6 `wlan0.ra`) | Reglas **Tier 1 + Tier 2 (OTA) + Tier 3 (Allowlist)** activas en [`adguard-firetv-vega.txt`](../dns/adguard-firetv-vega.txt) | La privacidad real y el corte de rastreadores de Amazon dependen de aplicar estas reglas en **AdGuard Home (`<ADGUARD_DNS_IP>`)** y cerrar la fuga IPv6 del router. |

---

## 2. Paridad de Aplicaciones respecto a Xiaomi Smart TV

| Aplicación en Xiaomi TV | Equivalente en Fire TV Vega OS 2.1 | Paquete Vega OS | Estado / Acción |
|---|---|---|---|
| **Launcher CleanYourTV (`Rick Liquid Glass`)** | **Rick Glass Hub** (app nativa `.vpkg`) | `com.cleanyourtv.rickglasshub` | **Instalada y verificada (`VISIBLE`)**. |
| **Jellyfin / UGREEN NAS** | **Jellyfin NAS** (app nativa `.vpkg`) | `com.cleanyourtv.jellyfinnas` | **Instalada y verificada (`VISIBLE`)**. |
| **Spotify** (`com.spotify.tv.android`) | **Spotify** (Appstore nativa Vega OS) | *(instalar desde tienda)* | Instalar desde la tienda del Fire TV y fijar en posición 1. |
| **Netflix** (`com.netflix.ninja`) | **Netflix** | `com.netflix.kepler` | **Instalada de serie** — fijar en posición 2. |
| **Prime Video** (`com.amazon.amazonvideo.livingroom`) | **Prime Video** | `com.amazon.frenchpress` | **Instalada de serie** — fijar en posición 3. |
| **YouTube** (`com.google.android.youtube.tv`) | **YouTube** | `com.amazon.firetv.youtube` | **Instalada de serie** — fijar en posición 4. |
| **DIGI TV** (`ro.digionline.tv`) | **DIGI TV** | `ro.digionline.tv` | **Instalada nativamente** — mantener junto al dock. |
| **RTVE Play / Mitele** | Apps eliminadas | `com.rtve.androidtv`, `tv.accedo.mitele_xdk` | **Desinstaladas por CLI** (`vega device uninstall-app`). |
| **Amazon Music** | App de primera parte | `com.amazon.music.kepler` | Bloqueada contra desinstalación por Vega OS (`No permission`). |

---

## 3. Comandos de Gestión de las Apps Propias (`.vpkg`)

Desde el portátil Arch Linux (o vía puente SSH desde Windows con `unset TMPDIR;`):

```bash
# Lanzar Rick Glass Hub en el televisor
vega device launch-app --device <FIRETV_IP>:5555 --appName com.cleanyourtv.rickglasshub.main

# Lanzar Jellyfin NAS en el televisor
vega device launch-app --device <FIRETV_IP>:5555 --appName com.cleanyourtv.jellyfinnas.main

# Desinstalar cualquiera de las dos si deseas revertir
vega device uninstall-app --device <FIRETV_IP>:5555 --appName com.cleanyourtv.rickglasshub
vega device uninstall-app --device <FIRETV_IP>:5555 --appName com.cleanyourtv.jellyfinnas
```

---

## 4. Checklist Final para Completar Privacidad y Seguridad (AdGuard Home + Router + Cierre VDA)

> **Por qué esto requiere tu intervención:** AdGuard Home (`<ADGUARD_DNS_IP>`) y tu router (`192.168.1.1`) están protegidos por tus credenciales de administración, y Vega OS no expone comandos CLI para editar perfiles DNS/Wi-Fi (`ace mw wifi_cli get_config` devuelve error `-7`).

1. **En AdGuard Home (`http://<ADGUARD_DNS_IP>:3000`):**
   - Pega [`fire-tv-vega/dns/adguard-firetv-vega.txt`](../dns/adguard-firetv-vega.txt) en **Filtros → Reglas de filtrado personalizadas** (incluye **Tier 2** para congelar OTA de Amazon).
   - Activa **HaGeZi's Multi PRO** y **Perflyst & Dandelion Sprout Smart-TV Blocklist** en **Listas de bloqueo DNS**.
2. **Cerrar fuga DNS IPv6 / DNS secundario (detectada en `/etc/resolv.conf`):**
   - En el Fire TV (Wi-Fi → IP estática): fija `<FIRETV_IP>`, puerta de enlace `192.168.1.1`, **DNS 1 = `<ADGUARD_DNS_IP>`** y deja **DNS 2 vacío**.
   - En tu router (`192.168.1.1`): desactiva el anuncio DNS IPv6 por RA/DHCPv6 (o apúntalo a AdGuard Home) para que las consultas IPv6 no esquiven el bloqueo.
3. **En el menú del Fire TV (con el mando):**
   - *Configuración → Preferencias → Configuración de privacidad*: desactivar **Datos de uso del dispositivo**, **Recopilar datos de uso de aplicaciones** y **Anuncios basados en intereses**.
   - *Configuración → Preferencias → Contenido destacado*: desactivar **Reproducción automática de vídeo** y **audio**.
   - Instala **Spotify** desde la Appstore y coloca **Rick Glass Hub** y **Jellyfin NAS** al principio de tu fila de aplicaciones.
4. **Blindaje final de seguridad (cerrar puerto `5555`):**
   - En *Configuración → Mi Fire TV → Opciones para desarrolladores*, desactiva **Depuración TCP/IP** y **Opciones para desarrolladores**, y verifica desde Windows:
     ```powershell
     powershell -ExecutionPolicy Bypass -File fire-tv-vega\scripts\05_verify_vda_closed.ps1
     ```
