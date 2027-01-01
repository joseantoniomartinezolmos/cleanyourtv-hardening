# 04. Manual de Restauración Completa y Cierre de Seguridad

Todo cambio aplicado en este perfil está pensado para ser **reversible al 100 %**.

---

## 1. Reversión de Cambios en el Fire TV (Vega OS 2.1)

### Paso A — Revertir acciones ejecutadas por script (si se aplicó un manifiesto)
1. Asegúrate de tener el puente SSH y el Fire TV accesible en `<FIRETV_IP>:5555`.
2. Ejecuta desde la raíz del repositorio:
   ```powershell
   powershell -ExecutionPolicy Bypass -File fire-tv-vega\scripts\04_restore.ps1
   ```
3. El script leerá `fire-tv-vega/backups/applied_actions.json`, mostrará cada comando inverso exacto y pedirá confirmar escribiendo `SI-RESTAURAR`.

### Paso B — Revertir ajustes manuales del Fire TV
Si deseas devolver la interfaz y privacidad del stick a valores de fábrica:
- **Configuración → Preferencias → Contenido destacado:** volver a activar reproducción automática de vídeo/audio.
- **Configuración → Preferencias → Configuración de privacidad:** reactivar las opciones deseadas.

---

## 2. Reversión de Reglas DNS en AdGuard Home (`<ADGUARD_DNS_IP>`)

Si alguna aplicación deja de cargar o deseas volver a la resolución sin bloqueo para el Fire TV:
1. Abre **AdGuard Home** (`<ADGUARD_DNS_IP>`).
2. En **Filtros → Reglas de filtrado personalizadas**, comenta o elimina el bloque copiado de [`dns/adguard-firetv-vega.txt`](../dns/adguard-firetv-vega.txt) (especialmente si activaste las reglas **Tier 2 de bloqueo OTA** y ahora deseas actualizar el sistema).
3. Si alguna app concreta falla por una regla concreta, revisa el **Registro de consultas (Query Log)** filtrando por la IP `<FIRETV_IP>` y añade una excepción `@@||dominio-bloqueado.com^` con el botón *Desbloquear*.

---

## 3. Blindaje Final de Seguridad (Cierre Obligatorio del Puerto VDA `5555`)

> **Muy importante:** Al igual que en la Xiaomi TV se cerró ADB al terminar, **no dejes el puerto VDA `5555` abierto** en tu red Wi-Fi tras finalizar las pruebas y configuración.

1. En el Fire TV ve a: **Configuración → Mi Fire TV → Opciones para desarrolladores**.
2. Desactiva **Depuración TCP/IP** (o *Depuración de red / VDA*).
3. Desactiva **Opciones para desarrolladores** (si no vas a realizar desarrollo activo de apps `.vpkg`).
4. Desde tu PC Windows, comprueba que el puerto ha quedado herméticamente cerrado ejecutando:
   ```powershell
   powershell -ExecutionPolicy Bypass -File fire-tv-vega\scripts\05_verify_vda_closed.ps1
   ```
   El resultado esperado debe ser:
   `[CERRADO] El puerto VDA <FIRETV_IP>:5555 no responde.`

5. *(Opcional, en el portátil Arch Linux)* Si usaste autorización temporal por `vega devmode` y quieres revocar la sesión en el portátil:
   ```bash
   vega devmode logout
   ```
