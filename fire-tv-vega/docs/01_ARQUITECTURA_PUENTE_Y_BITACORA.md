# 01. Arquitectura del Puente de Ejecución y Bitácora Técnica

Este documento registra la arquitectura real montada para controlar un dispositivo **Vega OS 2.1** desde un entorno **Windows**, las decisiones técnicas tomadas y la solución exacta a cada bloqueo encontrado durante la puesta en marcha.

---

## 1. Arquitectura de Ejecución (`Windows → Tailscale → Arch Linux → Fire TV`)

```mermaid
flowchart TB
    subgraph PC["PC Windows (Estación de Control)"]
        PS["Scripts PowerShell 5.1 (fire-tv-vega/scripts/)"]
        ENV[".env local (IPs, puerto, usuario, MAC, serial)"]
    end

    subgraph VPN["Red Privada Mesh"]
        TS["Tailscale (cifrado WireGuard punto a punto)"]
    end

    subgraph ARCH["Portátil Arch Linux Omarchy (VEGA_BRIDGE_HOST)"]
        SSHD["Servidor OpenSSH (sshd) / Tailscale SSH"]
        VEGA["Vega CLI 1.4.10 + Vega SDK 2.0.15159 (~/.bashrc PATH)"]
        VDA["Demonio VDA en tcp:5037 (con unset TMPDIR)"]
    end

    subgraph LAN["Red Doméstica Wi-Fi (WIFI_SSID)"]
        FTV["Amazon Fire TV Stick HD AFTCL001\nVega OS 2.1 (FIRETV_IP:5555)"]
        DNS["NAS UGREEN (ADGUARD_DNS_IP)\nAdGuard Home DNS"]
    end

    PS --> ENV
    PS -->|"ssh -o BatchMode=yes"| TS
    TS --> SSHD
    SSHD -->|"unset TMPDIR; vega ..."| VEGA
    VEGA --> VDA
    VDA -->|"VDA TCP/IP puerto 5555"| FTV
    FTV -->|"DNS puerto 53"| DNS
```

---

## 2. Bitácora Real de Implementación y Problemas Resueltos

### Hito 1 — Identificación del Sistema Operativo Real (Vega OS 2.1 vs. Fire OS)
- **Situación:** Se partía del repositorio *CleanYourTV* diseñado para Android TV / Fire OS (donde existen ADB y APKs).
- **Hallazgo:** Al desbloquear las opciones de desarrollador del Fire TV Stick HD (2.ª gen., `AFTCL001`) y revisar el código QR oficial (`https://developer.amazon.com/apps-and-games/vega`), se confirmó que el stick ejecuta **Vega OS 2.1** (`2802010053520`, Home `1.72.0.433302.0`), basado en Linux + React Native y **sin runtime Android**.
- **Decisión:** Descartar por completo herramientas ADB/Android (`pm`, APKs, `com.gathin.tvhome`) sobre este dispositivo y aislarlo en `fire-tv-vega/` manteniendo intacta la Xiaomi TV.

---

### Hito 2 — Incompatibilidad de Vega SDK en Windows → Puente Arch Linux + Tailscale
- **Problema:** Amazon solo distribuye e instala oficialmente **Vega SDK** en **Ubuntu x86_64** y **macOS**; no existe soporte nativo en Windows.
- **Solución:**
  1. Se instaló **Vega CLI (`1.4.10`)** y **Vega SDK (`2.0.15159`)** en un portátil con **Arch Linux (Omarchy)** conectado a la misma red Wi-Fi (`<WIFI_SSID>`) que el Fire TV.
  2. Se habilitó `sshd` y se enlazó el portátil mediante **Tailscale** (`<VEGA_BRIDGE_HOST>`) para ejecutar cualquier comando remotamente desde Windows:
     ```powershell
     ssh <VEGA_BRIDGE_USER>@<VEGA_BRIDGE_HOST> "unset TMPDIR; /home/<VEGA_BRIDGE_USER>/vega/bin/vega <subcomando>"
     ```

---

### Problema 1 — `[Errno 122] Disk quota exceeded` durante la instalación en Arch Linux
- **Síntoma:** Al ejecutar el instalador `get_vvm.sh` para desplegar el Vega SDK, la extracción del *Vega Virtual Device (VVD)* fallaba exactamente al **94 %** con `[Errno 122] Disk quota exceeded`.
- **Causa raíz:** En Arch Linux `/tmp` está montado en RAM como `tmpfs` con un límite de solo **3.7 GB**, insuficiente para descomprimir los artefactos del SDK.
- **Solución aplicada:**
  1. Redirigir temporalmente los archivos temporales hacia `/home` (con ~194 GB libres):
     ```bash
     mkdir -p "$HOME/vega/tmp"
     export TMPDIR="$HOME/vega/tmp"
     ```
  2. Completar la instalación de `get_vvm.sh`.
  3. Eliminar el directorio temporal `~/vega/tmp` al terminar y registrar el binario en `~/.bashrc`:
     ```bash
     export PATH="$HOME/vega/bin:$PATH"
     ```

---

### Problema 2 — `http 401: invalid_token / Failed to verify vendor registration` en `vega devmode login`
- **Síntoma:** Al vincular la cuenta en el navegador (`amazon.com/us/code`), la web confirmaba la autorización OAuth básica, pero la CLI `vega devmode login` devolvía error HTTP 401 y rechazaba el registro de desarrollador.
- **Causa raíz:** La cuenta de Amazon utilizada no tenía dado de alta el perfil gratuito de desarrollador en **Amazon Developer Console**.
- **Solución aplicada:**
  1. Completar el registro gratuito en `https://developer.amazon.com`.
  2. Limpiar el token inválido en caché local:
     ```bash
     vega devmode logout
     vega devmode login
     ```

---

### Problema 3 — `cannot open /home/<user>/vega/tmp/vda.1000.log` al arrancar VDA
- **Síntoma:** Tras borrar `~/vega/tmp` al acabar la instalación, el demonio VDA (`tcp:5037`) fallaba al arrancar porque intentaba abrir su log dentro de esa ruta ya eliminada.
- **Causa raíz:** La variable de entorno `TMPDIR` seguía exportada en la sesión abierta de shell apuntando a `$HOME/vega/tmp`.
- **Solución aplicada:** Ejecutar `unset TMPDIR` (y mantener `unset TMPDIR;` de forma sistemática en todos nuestros scripts SSH) para que `vda` utilice `/tmp` en ejecución normal.

---

### Hito 3 — Activación de Modo Desarrollador y Conexión VDA TCP/IP
- **Procedimiento verificado en el dispositivo:**
  1. En el Fire TV: **Configuración → Mi Fire TV → Acerca de** → pulsar **7 veces** sobre el nombre del dispositivo hasta desbloquear *Opciones para desarrolladores*.
  2. Vincular el código de 6 dígitos mostrado en pantalla desde el host Arch Linux:
     ```bash
     vega devmode enable-device --code <CODIGO_6_DIGITOS>
     ```
  3. Activar la depuración por **TCP/IP** (puerto `5555`) en el Fire TV.
  4. Conectar por Wi-Fi desde Vega CLI:
     ```bash
     vega exec vda connect <FIRETV_IP>:5555
     ```

---

### Problema 4 — Autenticación SSH no interactiva desde Windows hacia Arch Linux (`Permission denied`)
- **Síntoma:** Al probar `ssh -o BatchMode=yes <VEGA_BRIDGE_USER>@<VEGA_BRIDGE_HOST>` desde Windows, `sshd` responde en el puerto 22 pero deniega el acceso porque Windows no tiene aún clave autorizada en Arch Linux (`~/.ssh/authorized_keys` o Tailscale SSH).
- **Soluciones disponibles (elegir una en el portátil Arch Linux):**
  - **Opción A (más rápida — Tailscale SSH):**
    ```bash
    sudo tailscale set --ssh
    ```
  - **Opción B (clave pública OpenSSH desde Windows):**
    ```powershell
    ssh-keygen -t ed25519 -f "$env:USERPROFILE\.ssh\id_ed25519" -N '""'
    Get-Content "$env:USERPROFILE\.ssh\id_ed25519.pub" | ssh <VEGA_BRIDGE_USER>@<VEGA_BRIDGE_HOST> "mkdir -p ~/.ssh && chmod 700 ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys"
    ```
- **Nota de seguridad:** Los scripts de `fire-tv-vega/scripts/` nunca almacenan contraseñas ni tocan `~/.ssh` automáticamente; validan `BatchMode=yes` y muestran estas instrucciones si aún falta autorizar el enlace.
