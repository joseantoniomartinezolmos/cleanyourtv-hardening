# 01. Copia de Seguridad y Mecanismos de Reversión

**Fecha del respaldo:** 04 de Noviembre de 2026  
**Dispositivo:** Xiaomi MiTV-AFKR0 (`<XIAOMI_TV_IP>:5555`)  

---

## 1. Inventario de Archivos de Respaldo

Todos los archivos originales sin modificar se encuentran almacenados en la carpeta `backup/`:

*   `backup/packages_all.txt`: Lista completa de los 120 paquetes con sus rutas de instalación en `/system`, `/product`, `/system_ext` y `/data`.
*   `backup/packages_disabled.txt`: Registro de paquetes deshabilitados al momento inicial (vacío; ningún paquete estaba deshabilitado).
*   `backup/getprop.txt`: Volcado completo de todas las propiedades del sistema operativo y firmware.
*   `backup/settings_global.txt`: Ajustes del proveedor de configuraciones globales (incluyendo DNS, red y estado de depuración).
*   `backup/settings_secure.txt`: Ajustes seguros de Android (usuarios, accesibilidad y componentes de entrada).
*   `backup/settings_system.txt`: Ajustes del sistema (audio, pantalla y volumen).
*   `backup/home_activities.txt`: Diagnóstico de las actividades que reclaman la acción `HOME`.
*   `backup/display_info.txt`: Resolución física (1920x1080) y densidad física (320 dpi).

---

## 2. Cómo Restaurar el Televisor a su Estado Original

Si en cualquier momento se desea restaurar el sistema por completo a su estado inicial, se puede ejecutar el script de restauración:

### Opción A (Reversión completa automática vía PowerShell):
```powershell
.\backup\restore_tv.ps1
```

### Opción B (Manual vía comandos ADB):
Para reactivar cualquier paquete individual que se haya desactivado:
```bash
python tools/tv.py "pm enable <nombre_del_paquete>"
```

Para restablecer el launcher original de Google TV:
```bash
python tools/tv.py "pm enable com.google.android.apps.tv.launcherx"
python tools/tv.py "cmd package set-home-activity com.google.android.apps.tv.launcherx/.home.HomeActivity"
```

Para restablecer el modo de DNS automático (quitar AdGuard DNS):
```bash
python tools/tv.py "settings put global private_dns_mode opportunistic"
```
