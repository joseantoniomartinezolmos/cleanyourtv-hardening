# Limpieza y privacidad en dos televisores

Cómo quité publicidad, telemetría y aplicaciones impuestas de dos televisores muy distintos sin romperlos, **con todo reversible** y midiendo el resultado en el aparato real.

![Android TV](https://img.shields.io/badge/Android_TV_11-ADB-3DDC84?logo=android&logoColor=white)
![Vega OS](https://img.shields.io/badge/Fire_TV-Vega_OS_2.1-FF9900)
![AdGuard](https://img.shields.io/badge/DNS-AdGuard_Home-67B279?logo=adguard&logoColor=white)
![PowerShell](https://img.shields.io/badge/Scripts-PowerShell-5391FE?logo=powershell&logoColor=white)

| | Xiaomi (Android TV 11) | Fire TV Stick HD (Vega OS 2.1) |
|---|---|---|
| Acceso | ADB por la red local | VDA, a través de un portátil Linux |
| Aplicaciones | 31 paquetes desactivados, recuperables | El sistema no lo permite: se comprobó y se documentó |
| Rastreo y anuncios | DNS privado (DoT) | Reglas propias en AdGuard Home |
| Al terminar | Depuración cerrada y verificada | Depuración cerrada y verificada |

## Lo más interesante

**Fuga de DNS por IPv6.** El Fire TV usaba mi filtro DNS por IPv4, pero el router le anunciaba además dos servidores IPv6 del operador. Parte de las consultas se saltaba el bloqueo sin que nada lo indicara. Apareció al leer `/etc/resolv.conf` en el propio aparato. [Ver la auditoría](fire-tv-vega/docs/02_AUDITORIA_VDA_SOLO_LECTURA.md).

```text
nameserver <ADGUARD_DNS_IP>     ← mi filtro
nameserver 192.168.1.1          ← el router, de respaldo
nameserver <ISP_IPV6_DNS_1>     ← el operador: se salta el filtro
nameserver <ISP_IPV6_DNS_2>     ← el operador: se salta el filtro
```

**Saber cuándo parar.** Vega OS no es Android: el usuario de depuración vive en un entorno aislado y no puede desactivar paquetes. Tras confirmarlo con cuatro pruebas dejé de insistir y pasé el control a la red.

## Método

```mermaid
flowchart LR
    A[Copia de seguridad] --> B[Auditoría de solo lectura] --> C[Cambio pequeño] --> D[Comprobar en el aparato]
    D -->|falla| E[Revertir] --> B
    D -->|funciona| F[Cerrar la depuración]
```

## Contenido

- **Fire TV:** [documentación](fire-tv-vega/docs/01_ARQUITECTURA_PUENTE_Y_BITACORA.md), [scripts](fire-tv-vega/scripts) y [reglas DNS](fire-tv-vega/dns/adguard-firetv-vega.txt).
- **Xiaomi:** [diagnóstico](xiaomi-tv/docs/00_PLAN_Y_DIAGNOSTICO.md), [lista de paquetes](xiaomi-tv/debloat_xiaomi.txt) y [restauración](xiaomi-tv/docs/01_BACKUP_Y_SEGURIDAD.md).

Los scripts leen las direcciones de un fichero `.env` ([plantilla](.env.example)). Los nombres de paquetes dependen del modelo y la versión: no los apliques a otro televisor sin revisarlos.

## Créditos

El launcher y las herramientas ADB del televisor Xiaomi son de **[CleanYourTV](https://github.com/Gathin23/cleanyourtv)**, de Gathin (MIT). Ese código no está aquí; algunos comandos de la documentación lo necesitan. Este repositorio contiene mi trabajo sobre él: la auditoría, la adaptación a mis equipos, los scripts, las reglas DNS y todo lo de Vega OS.

## Licencia

[MIT](LICENSE)
