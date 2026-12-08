# Debloat (limpiador) para el Honor 200 con MagicOS

Quita la basura que Honor instala de fábrica — sugerencias de apps, publicidad y bloatware — sin root y de forma reversible.

Cómo funciona: usa `adb` (Android Debug Bridge) y el comando `pm uninstall --user 0`, que desinstala la app solo para tu usuario, sin borrarla del sistema. Por eso se puede restaurar.

## Qué hace

| Script | Función |
|---|---|
| [`debloat-honor200.ps1`](debloat-honor200.ps1) | Desinstala 36 apps de Honor, desactiva la tienda y ofrece un **menú interactivo** para desinstalar apps de terceros |
| [`restore-honor200.ps1`](restore-honor200.ps1) | Restaura todo lo que quitó el script anterior |

## Qué se elimina

- **Sugerencias de apps / publicidad:** Tips, Magazine de pantalla de bloqueo, página de inicio del navegador, autoinstalación del operador, búsqueda de Honor.
- **Juegos:** Centro de juegos, Asistente de juegos, Game Kit.
- **Bloatware:** Wallet, Salud, Honor Office, Correo, editores y reproductores, Magic Avatar/Translate/Voice, Lens, Espejo, Control remoto, Espacio paralelo, fondos vivos, guías, etc.
- **Tienda de Honor (`com.hihonor.appmarket`):** se **desactiva** (no se desinstala).

> **El debloat de Honor no toca:** apps de terceros (solo se quitan si tú las eliges en el menú), ni componentes críticos (launcher, contactos, cámara, teléfono, ajustes, galería, reloj, administrador de archivos ni el servicio de notificaciones push).

## Menú de apps de terceros

Al final, el script pregunta si quieres **desinstalar apps de terceros**. Si respondes `s`, muestra un **menú enumerado** de todas las apps instaladas (con nombre amigable cuando se conoce) para que elijas cuáles quitar:

```text
   1. TikTok                com.zhiliaoapp.musically
   2. Temu                  com.einnovation.temu
   3. BBVA                  com.bancomer.mbanking
  ...
Numeros a desinstalar (ej: 1,3,5-8), 'a' = todas, 'q' = cancelar: 1,2
```

- Acepta números sueltos (`1,3`), rangos (`5-8`), `a` (todas) o `q` (cancelar).
- Antes de desinstalar pide **confirmación**.

> ⚠️ La desinstalación de apps de terceros **es definitiva** (no se revierte con `restore-honor200.ps1`; habría que reinstalar desde Play Store).

## Omitir partes

Puedes saltarte secciones con parámetros:

```powershell
.\debloat-honor200.ps1 -SkipThirdParty   # solo el debloat de Honor, sin menú
.\debloat-honor200.ps1 -SkipHonor        # solo el menú de terceros
```

## Requisitos

- Windows con **PowerShell**.
- **adb** instalado y en el `PATH` (se recomienda [platform-tools](https://developer.android.com/tools/releases/platform-tools) actualizado).
- **Depuración USB** activada en el teléfono y autorizada en la PC.

## Uso

1. Conecta el teléfono por USB y verifica que aparezca en:
   ```powershell
   adb devices
   ```
2. Ejecuta el debloat:
   ```powershell
   .\debloat-honor200.ps1
   ```
3. Para revertir todo:
   ```powershell
   .\restore-honor200.ps1
   ```

## Cómo funciona (y por qué es seguro)

El script usa `pm uninstall --user 0`, que **desinstala la app solo para el usuario actual** sin borrarla del sistema. Por eso la basura de Honor se puede restaurar con `pm install-existing`. La tienda se desactiva con `pm disable-user`. Las apps de terceros elegidas en el menú también se quitan con `pm uninstall --user 0`, pero en su caso es una desinstalación definitiva (no aplica `install-existing`).

## Avisos

- Al desactivar la tienda de Honor, las apps del sistema de Honor **dejarán de actualizarse** por esa vía.
- Revisa la lista de paquetes antes de ejecutar y ajusta a tu gusto (por ejemplo, quita `com.hihonor.email` si usas el correo de Honor).

## Licencia

Libre de usar, modificar y compartir. Sin garantías: úsalo bajo tu propia responsabilidad.
