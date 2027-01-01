# 03. Bloqueo de Anuncios, Telemetría y Privacidad (AdGuard Home + Ajustes Vega OS)

Al igual que en la Xiaomi Smart TV se logró limpieza de anuncios y rastreo con AdGuard DNS Privado (`dns.adguard-dns.com`), en el Fire TV Stick HD con **Vega OS 2.1** el bloqueo de red se realiza a través de tu servidor **AdGuard Home local en `<ADGUARD_DNS_IP>`** (alojado en el NAS UGREEN), al que el stick ya apunta directamente.

> **Ventaja en 1 GB de RAM:** El filtrado ocurre fuera del Fire TV. No consume CPU, no ocupa memoria RAM ni requiere instalar aplicaciones VPN en el stick.

---

## 1. Configuración Recomendada en AdGuard Home (`<ADGUARD_DNS_IP>`)

### A. Perfil de Cliente Dedicado para el Fire TV
1. En el panel web de **AdGuard Home** (`http://<ADGUARD_DNS_IP>:3000` o puerto de administración configurado):
2. Ve a **Configuración → Configuración de clientes → Añadir cliente**.
3. Identifica el dispositivo por su **IP (`<FIRETV_IP>`)** o **MAC (`<FIRETV_MAC>`)** (asegúrate de reservar la IP estática de este stick en tu router `<LAN_GATEWAY>` para que no cambie por DHCP).
4. Asígnale un nombre claro (ej. `FireTV-Vega-Stick-HD`) y mantén activado el bloqueo global + filtros recomendados.

### B. Listas de Bloqueo Comunitarias Recomendadas
En **Filtros → Listas de bloqueo DNS → Añadir lista de bloqueo → Elegir de la lista / Personalizada**:
1. **HaGeZi's Multi PRO** *(en la sección General de AdGuard Home)*: excelente equilibrio entre privacidad/telemetría IoT y cero falsos positivos en streaming.
2. **Perflyst and Dandelion Sprout's Smart-TV Blocklist** *(lista dedicada de Smart TV / Fire TV)*: bloquea telemetría, métricas ACR y publicidad de interfaz sin romper Prime Video ni Netflix.

### C. Reglas Personalizadas Quirúrgicas (`fire-tv-vega/dns/adguard-firetv-vega.txt`)
Copia el contenido de [`dns/adguard-firetv-vega.txt`](../dns/adguard-firetv-vega.txt) dentro de **Filtros → Reglas de filtrado personalizadas**:
- **Nivel 1 (Activo por defecto):** Telemetría de Amazon (`device-metrics-us*.amazon.com`, `fls-*.amazon.com`, `unagi-*.amazon.com`, `global.telemetry.insights.video.a2z.com`), banners patrocinados del Home (`mads.amazon.com`, `mads.amazon-adsystem.com`, `aax-*.amazon-adsystem.com`) y analítica no esencial (`ichnaea.netflix.com`, `app-measurement.com`).
- **Nivel 2 (Congelación OTA opcional — comentado por defecto):** Equivalente a congelar `com.xiaomi.mitv.updateservice` en la Xiaomi TV. Incluye `softwareupdates.amazon.com`, `updates.amazon.com` y los nodos de descarga de firmware.
  - *Nota:* En Vega OS 2.1 (sistema reciente que aún recibe parches de compatibilidad de apps), déjalo comentado si quieres seguir recibiendo mejoras de apps; descoméntalo si prefieres congelar exactamente la versión `2802010053520`.
- **Nivel 3 (Allowlist de seguridad `@@||...^`):** Protege la reproducción DRM, el inicio de sesión de Prime Video, Netflix (`nrdp.nccp.netflix.com`), la tienda de apps (`mas-ext*.amazon.com`), la sincronización horaria (`ntp-g7g.amazon.com`) y DIGI TV (`apitv-cdn.digionline.ro`).

### D. Nota Realista sobre Anuncios Dentro de Vídeo (SSAI) y DNS Hardcoded
1. **Anuncios dentro de Prime Video / Netflix con plan con anuncios:** Tanto Amazon como Netflix inyectan los anuncios dentro del mismo flujo CDN del vídeo (*Server-Side Ad Insertion*). **Ningún bloqueador DNS puede eliminarlos** sin romper la reproducción del vídeo; el DNS bloquea telemetría y publicidad de la interfaz del sistema.
2. **Evitar fuga por DNS secundario o DoH/DoT:** Comprueba en los ajustes de red del Fire TV que **solo** aparezca `<ADGUARD_DNS_IP>` como DNS (sin `8.8.8.8` ni `1.1.1.1` como DNS2). Si tu router lo soporta, bloquea/redirige las salidas al puerto `53` y `853` desde `<FIRETV_IP>` hacia `<ADGUARD_DNS_IP>`.

### E. Alerta Crítica Detectada en Fase 2: Fuga DNS por IPv6 (`wlan0.ra`) y DNS Secundario
En la auditoría real de `/etc/resolv.conf` del Fire TV se comprobó que `dhcpcd` está inyectando:
- `127.0.0.1`
- `<ADGUARD_DNS_IP>` (AdGuard Home)
- `192.168.1.1` (puerta de enlace como DNS2 IPv4)
- **Dos servidores DNS IPv6 públicos del operador ISP recibidos por `wlan0.ra`**

**Por qué importa:** Si el dispositivo o cualquiera de sus apps realiza consultas DNS hacia los DNS IPv6 del operador o hace *fallback* a `192.168.1.1`, **AdGuard Home queda puenteado** y volverán métricas y anuncios.

**Cómo corregirlo en tu red local:**
1. **En el Fire TV (Ajustes de Red Wi-Fi → Avanzado / IP estática):** asigna IP fija `<FIRETV_IP>`, puerta de enlace `192.168.1.1`, **DNS 1 = `<ADGUARD_DNS_IP>`** y deja **DNS 2 vacío** (o repite `<ADGUARD_DNS_IP>` en lugar de `192.168.1.1`).
2. **En tu router (`192.168.1.1`):**
   - Si tu router permite configurar el **DNS IPv6 por RA/DHCPv6**, apunta ese DNS IPv6 a la dirección IPv6 local de tu NAS con AdGuard Home; **o bien**
   - Desactiva el anuncio de servidores DNS IPv6 (RDNSS / IPv6 LAN) para que toda la resolución de la LAN pase exclusivamente por AdGuard Home (`<ADGUARD_DNS_IP>`).

---

## 2. Checklist Manual de Minimalismo y Privacidad Dentro del Fire TV (Vega OS 2.1)

Para acercar el comportamiento visual del Fire TV al minimalismo del tema *Rick Liquid Glass* de Xiaomi sin poder cambiar el launcher:

### Privacidad y Telemetría (Configuración → Preferencias → Configuración de privacidad)
- [ ] **Datos de uso del dispositivo:** `DESACTIVADO`
- [ ] **Recopilar datos de uso de aplicaciones:** `DESACTIVADO`
- [ ] **Anuncios basados en intereses:** `DESACTIVADO`

### Reducción de Ruido Visual en el Home (Configuración → Preferencias → Contenido destacado)
- [ ] **Permitir reproducción automática de vídeo:** `DESACTIVADO` *(ahorra RAM, CPU y evita trailers molestos al encender)*
- [ ] **Permitir reproducción automática de audio:** `DESACTIVADO`

### Notificaciones y Rendimiento (Configuración → Preferencias → Configuración de notificaciones)
- [ ] **No interrumpir / Ocultar notificaciones promocionales:** `ACTIVADO` *(evita pop-ups comerciales)*
- [ ] **Supervisión de datos / Monitorización innecesaria:** `DESACTIVADO` si no se necesita

### Barra de Aplicaciones Igual que el Dock de Xiaomi
Fija las aplicaciones en este orden exacto al principio de la barra de inicio (pulsando el botón Menú `≡` sobre cada icono → *Mover* / *Mover al principio*):
1. **Spotify**
2. **Netflix**
3. **Prime Video**
4. **YouTube**
5. *(En caso de estar disponibles en la tienda Vega OS)* **Jellyfin** / cliente web hacia NAS y **DIGI TV**.
6. Desinstala cualquier app preinstalada o promocional que no vayas a utilizar para conservar el máximo de los **4.57 GB** de almacenamiento y el **1 GB de RAM**.
