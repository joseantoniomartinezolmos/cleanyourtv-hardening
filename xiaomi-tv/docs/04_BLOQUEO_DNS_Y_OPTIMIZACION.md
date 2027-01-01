# 04. Configuración de DNS Privado y Optimización de Rendimiento

**Objetivo:** Eliminar anuncios, rastreadores y telemetría de aplicaciones a nivel de red, sin instalar aplicaciones VPN consumidoras de memoria RAM.

---

## 1. Configuración de AdGuard DNS Privado

*   **Servidor DNS Privado:** `dns.adguard-dns.com`
*   **Modo de DNS:** `hostname` (DNS-over-TLS estricto)
*   **Protocolo:** DoT (DNS over TLS en puerto 853)
*   **Comandos aplicados:**
    ```bash
    settings put global private_dns_specifier dns.adguard-dns.com
    settings put global private_dns_mode hostname
    ```

### Comprobación de Conectividad y Latencia
Tras la configuración, se realizaron pruebas de resolución de dominios directamente desde el televisor:
*   Ping a `1.1.1.1`: 8.28 ms promedio (0% paquetes perdidos).
*   Ping a `google.com` (resolución DNS cifrada activa): 22.84 ms promedio (0% paquetes perdidos).

---

## 2. Ventajas para Puntos de Acceso Móviles (Hotspots)

Dado que este televisor operará conectándose a zonas Wi-Fi móviles (puntos de acceso compartidos de teléfonos móviles personales o de amigos):
1. **Configuración Cero en los Teléfonos:** No es necesario configurar nada en el teléfono que comparte internet. El propio televisor fuerza todas sus peticiones de red por el túnel cifrado TLS hacia AdGuard.
2. **Ahorro de Datos Móviles:** Al bloquear las peticiones de anuncios publicitarios, vídeo-banners y balizas de rastreo en segundo plano, se reduce considerablemente el consumo de la tarifa de datos móviles.
3. **Persistencia Total:** El ajuste de DNS Privado persiste tras reinicios y se aplica automáticamente a cualquier nueva red Wi-Fi o punto de acceso al que se vincule el televisor.

---

## 3. Reversión / Desactivación de DNS Privado

Si en alguna red Wi-Fi restrictiva (por ejemplo, hoteles o puntos de acceso públicos con portales cautivos que bloqueen el puerto 853) se requiere volver al modo automático:
```bash
python tools/tv.py "settings put global private_dns_mode opportunistic"
```

---

## 4. Diagnóstico y Resolución de Conflicto de Red con Tailscale y DIGI TV

### Síntoma Reportado:
Al abrir la app **DIGI TV** (`ro.digionline.tv`), la aplicación mostraba el error:  
> *"Please check your network connection and try again"* (Comprueba tu conexión de red e inténtalo de nuevo).

### Diagnóstico Técnico en Profundidad:
1. **Interceptación de DNS por MagicDNS (`100.100.100.100`):**
   * Por defecto, el cliente Android de Tailscale activa *"Use Tailscale DNS"*, lo que redirige todas las peticiones DNS del sistema operativo hacia la IP virtual `100.100.100.100` (MagicDNS) a través de la interfaz de red virtual `tun1`.
   * Al no estar configurado un servidor DNS ascendente (upstream resolver) en el panel de Tailscale, todas las peticiones a dominios públicos fallaban con `ping: unknown host apitv-cdn.digionline.ro` y `ping: unknown host google.com`.
2. **Conflicto de Enrutamiento de Subred Local (`192.168.1.0/24`):**
   * El nodo Tailscale tenía una subred anunciada y aceptada `192.168.1.0/24 dev tun1`, la cual colisionaba directamente con la subred Wi-Fi física local del router DIGI (`<WIFI_SSID>` en `<XIAOMI_TV_IP>/24`).
3. **Detección de Interfaz VPN por parte de DIGI TV:**
   * La aplicación DIGI TV exige conexión directa al operador DIGI para autenticación y streaming de canales; al detectar la capacidad de red `TRANSPORT_VPN` activa a través de Tailscale, bloqueaba el inicio.

### Soluciones Aplicadas y Verificadas:
1. **Desactivación de "Use Tailscale DNS":**
   * En Ajustes de Tailscale → **DNS settings** → se desactivó *"Use Tailscale DNS"*. Ahora Tailscale indica: *"Not using Tailscale DNS. This device is using the system DNS resolver"*, permitiendo que el DNS seguro DoT de AdGuard (`dns.adguard-dns.com`) resuelva siempre sin interferencias.
2. **Configuración de Split Tunneling (Túnel Dividido / Excluded Apps):**
   * En Ajustes de Tailscale → **App split tunneling** → se marcaron como **aplicaciones excluidas**:
     * `DIGI TV` (`ro.digionline.tv`)
     * `Netflix` (`com.netflix.ninja`)
     * `Prime Video` (`com.amazon.amazonvideo.livingroom`)
     * `Spotify` (`com.spotify.tv.android`)
     * `Xiaomi TV+` (`com.mitv.tvhome.mitvplus`)
     * `YouTube` (`com.google.android.youtube.tv`)
   * Esto garantiza que todas las aplicaciones de streaming salgan a internet directamente por la conexión física Wi-Fi o datos móviles, saltándose el túnel VPN incluso si Tailscale está encendido.
3. **Estado por Defecto de Tailscale:**
   * Se dejó Tailscale en estado **Disconnected** (Desconectado) por defecto. Solo se activará manualmente cuando se desee enlazar remotamente con el NAS fuera de casa.
4. **Prueba y Validación Definitiva:**
   * Al lanzar `ro.digionline.tv`, la app cargó inmediatamente la pantalla de inicio de sesión con código PIN y código QR dinámico (`www.digi-tv.es/pin`), sin ningún mensaje de error de conexión.
   * Se probó DIGI TV tanto con Tailscale desconectado como con Tailscale conectado (gracias a Split Tunneling), funcionando al 100% en ambos escenarios.
