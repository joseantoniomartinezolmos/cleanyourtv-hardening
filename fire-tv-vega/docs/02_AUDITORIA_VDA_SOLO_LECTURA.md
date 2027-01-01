# 02. Fase 2 — Auditoría VDA en Solo Lectura (Vega OS 2.1)

> **Estado actual:** **Completada (100 % Solo Lectura)** sobre el dispositivo real mediante el puente `Windows → Tailscale → Arch Linux → Vega CLI 1.4.10 / VDA`. El volcado completo sin filtrar reside localmente en `fire-tv-vega/backups/` (excluido por `.gitignore`).

---

## 1. Entorno de Shell, Sistema y Recursos Reales

| Métrica | Valor Real Observado | Implicación Técnica |
|---|---|---|
| **Identidad de shell (`id`)** | `uid=5000(app_user) gid=30033` en grupos `104(aipc), 108(graphic), 130(downloadmgr), 256(package), 506(package-cache), 542(devmode), 5000(app_user)` | La shell corre encapsulada dentro de `minijail` (`com.amazon.dev.shell`), **sin privilegios de `root`**. |
| **Sistema / Kernel (`uname -a`, `/etc/os-release`)** | `Linux <FIRETV_HOSTNAME> 6.1.25-mainline+ armv7l GNU/Linux`, `OS 2.1 (TV Ship/535)`, versión `2802010053520`, `user/release-keys` | Arquitectura de 32 bits (`armv7l`). `/usr/bin`, `/usr/lib`, `/etc`, `/lib` montados en **solo lectura (`erofs`)**. |
| **Memoria RAM (`free -m`)** | Total: `974 MB` · Usada: `454 MB` · Libre inmediata: `93 MB` · Disponible: `411 MB` · Swap/ZRAM: `179 MB / 1023 MB` · Load average: `6.55` | El margen de RAM es muy ajustado: mantener el menor número de apps residentes y evitar procesos extra es crítico. |
| **Almacenamiento (`/data`, `df -h`)** | `/dev/mmcblk0p21`: `4.3 GB` totales, `1.6 GB` usados (`38%`), `2.7 GB` disponibles | Espacio suficiente para las apps esenciales sin saturar caché. |

---

## 2. Utilidades Reales y Hallazgos de `vpm`, `vlcm` y `vdcm`

### A. Herramientas disponibles en `vda shell`
- `/usr/bin/vpm` (*Vega Package Manager*): expone `vpm list packages|apps|categories`, `vpm info <id> --package`, `vpm disable (package <id> | default <id>)`, `vpm enable (package <id> | default <id>)`, `vpm get/set default`, `vpm uninstall <id>`.
- `/usr/bin/vlcm` (*Lifecycle Manager Tool*): expone `vlcm list`, `vlcm terminate-app`, `vlcm launch-app`, `vlcm dump-state`.
- `/usr/bin/vdcm` (*Device Config Manager Tool*): expone `vdcm get <key>` y `vdcm set <key> <value>`.
- No existe `pm`, ni `ip` (`ip addr`/`ip route` devuelven `command not found`; está disponible `netstat` y `ace mw wifi_cli get_net_state`).

### B. Launcher Nativo y Firma de Plataforma
- `vpm get default com.amazon.category.launcher` → `com.amazon.wakeuphandler.task`.
- `vpm list apps --category=com.amazon.category.launcher` devuelve: `com.amazon.vegaoobe.main`, `com.amazon.tahoe.main`, `com.amazon.wakeuphandler.task` y **`com.amazon.smplighthouse.launcher.main`** (`1.72.0.433302.0`, firmado por `CN=Platform Distributor CA, OU=Orpheus, O=Amazon Inc, C=US`).
- En `vlcm list`, `com.amazon.smplighthouse.launcher.main` corre como `VISIBLE PERMANENT` dentro de `framework.slice/essential` y solicita explícitamente servicios como `com.amazon.admanager.service.main`.

### C. Inventario Real de Paquetes (`vpm list packages`: 116 paquetes totales)
- **Apps de streaming/usuario objetivo YA instaladas de forma nativa:**
  - `ro.digionline.tv` (**DIGI TV** — disponible nativamente sin necesidad de APK Android)
  - `com.netflix.kepler` (**Netflix**)
  - `com.amazon.firetv.youtube` (**YouTube**)
  - `com.amazon.frenchpress` (**Prime Video**)
  - `com.amazon.cloud9` (**Amazon Silk Browser** — viable para abrir la interfaz web de **Jellyfin** en `http://<ADGUARD_DNS_IP>:8096`)
- **Ausentes respecto al dock de Xiaomi:**
  - **Spotify** (instalar desde la Appstore nativa de Vega OS)
  - **Jellyfin nativo** y **AirPlay / Tailscale** (no instalados; usar navegador Silk hacia Jellyfin en LAN).
- **Apps de usuario no usadas presentes en el dispositivo (equivalentes a las desactivadas en Xiaomi):**
  - `com.rtve.androidtv` (RTVE Play)
  - `tv.accedo.mitele_xdk` (Mitele)
  - `com.amazon.music.kepler` (Amazon Music)
- **Servicios activos de telemetría, publicidad y OTA observados en `vpm` / `vlcm list`:**
  - `com.amazon.admanager.service`, `com.amazon.recommendation.service`, `com.amazon.nativeminerva`, `com.amazon.device.telemetry.emitter`, `com.amazon.mediametrics.service`, `com.amazon.keplertelemetryclientimpl`, `com.amazon.otad`, `com.amazon.otad.ux`.

---

## 3. Hallazgo Crítico de Red: Fuga DNS por IPv6 (`wlan0.ra`) y DNS Secundario

Al leer `/etc/resolv.conf` en el dispositivo se detectó la siguiente lista de resolutores generada por `dhcpcd`:

```text
domain home
nameserver 127.0.0.1
nameserver <ADGUARD_DNS_IP>
nameserver 192.168.1.1
nameserver <ISP_IPV6_DNS_1>
nameserver <ISP_IPV6_DNS_2>
```

**Implicación:** Aunque el stick tiene configurado `<ADGUARD_DNS_IP>` en IPv4, el router anuncia por *Router Advertisement* (`wlan0.ra`) **dos servidores DNS IPv6 del operador ISP** más `192.168.1.1` como respaldo IPv4. Mientras esos servidores permanezcan en `/etc/resolv.conf`, **las consultas DNS IPv6 (AAAA/A) pueden esquivar AdGuard Home**. La corrección exacta está documentada en [`03_ADGUARD_HOME_DNS_Y_PRIVACIDAD.md`](03_ADGUARD_HOME_DNS_Y_PRIVACIDAD.md).

---

## 4. Resultados de Pruebas de Permisos `vpm disable` (Evidencia Real del Dispositivo)

Se ejecutaron pruebas controladas en vivo mediante `vega exec vda -s <FIRETV_IP>:5555 shell` para verificar si `uid=5000(app_user)` dentro de `minijail` tiene permisos para desactivar paquetes mediante `vpm disable package <id>`:

| Bloque | Comando ejecutado | Salida real del dispositivo | Resultado |
|---|---|---|---|
| **Bloque A (App terceros)** | `vpm disable package com.rtve.androidtv` | `error (No permission for operation )` | Bloqueado por `pkgmgrd` / sandbox |
| **Bloque A (App terceros)** | `vpm disable package tv.accedo.mitele_xdk` | `error (No permission for operation )` | Bloqueado por `pkgmgrd` / sandbox |
| **Bloque A (App Amazon Music)** | `vpm disable package com.amazon.music.kepler` | `error (No permission for operation )` | Bloqueado por `pkgmgrd` / sandbox |
| **Bloque B (Telemetría Amazon)** | `vpm disable package com.amazon.device.telemetry.emitter` | `error (No permission for operation )` | Bloqueado por `pkgmgrd` / sandbox |

### Conclusión Demostrada en Hardware Real
1. En **Vega OS 2.1 (`user/release-keys`)**, el usuario de depuración VDA (`app_user` dentro de `minijail`) **no tiene autorización** para desactivar paquetes por CLI (`vpm disable package`), ni siquiera aplicaciones de terceros instaladas desde la Appstore (`package distributor: Third Party`, como RTVE Play).
2. Al confirmarse el bloqueo en el primer paquete de telemetría (`com.amazon.device.telemetry.emitter`), se detuvo inmediatamente cualquier prueba adicional sobre paquetes de sistema.
3. En la comprobación posterior de salud (`vlcm list` y `vpm status`), el launcher (`com.amazon.smplighthouse.launcher.main`, pid `597`) y la validación de paquetes (`System Package Installation: success`, `Package Validation: success`) permanecieron intactos.
4. **Camino técnico confirmado:** La limpieza de apps no usadas se realiza desde la propia interfaz de **Ajustes → Aplicaciones** del Fire TV (desinstalación limpia con el mando), y la neutralización de telemetría, métricas, anuncios y actualizaciones OTA se realiza a nivel de red mediante **AdGuard Home** ([`adguard-firetv-vega.txt`](../dns/adguard-firetv-vega.txt)).
