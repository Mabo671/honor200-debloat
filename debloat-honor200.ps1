# ============================================================
#  Debloat Honor 200 (MagicOS) — version reversible
#  Uso:  .\debloat-honor200.ps1
# ============================================================
#  Parametros opcionales:
#    -SkipHonor      : no desinstala la basura de Honor
#    -SkipThirdParty : no muestra el menu de apps de terceros
#
#  Que hace:
#   1) Desinstala (solo para el usuario actual) apps "basura" de Honor
#   2) Desactiva la tienda de Honor (App Market)
#   3) Muestra un menu enumerado de apps de terceros para elegir
#      cuales desinstalar (opcional).
#
#  Importante:
#   - La basura de Honor se quita con `pm uninstall --user 0`, que NO
#     borra del sistema y se puede restaurar con restore-honor200.ps1
#   - Las apps de terceros SÍ se desinstalan de forma definitiva
#     (hay que reinstalarlas desde Play Store si se arrepiente).
#   - Requiere: adb en el PATH y Depuracion USB activada en el telefono.
#   - No toca componentes criticos (launcher, contactos, camara,
#     telefono, ajustes, notificaciones, etc.).
# ============================================================

param(
  [switch]$SkipHonor,
  [switch]$SkipThirdParty
)

$ErrorActionPreference = 'Stop'

# Ruta al adb.exe. Dejalo en 'adb' si ya esta en el PATH.
# Ejemplo alternativo:
#   $adb = 'C:\ruta\platform-tools\adb.exe'
$adb = 'adb'

# Paquetes de Honor a desinstalar (basura: sugerencias, publicidad, bloatware)
$honorPackages = @(
  'com.hihonor.tips',
  'com.hihonor.magazine',
  'com.hihonor.browserhomepage',
  'com.hihonor.autoinstallapkfrommcc',
  'android.autoinstalls.config.honor.device',
  'com.hihonor.search',
  'com.hihonor.searchservice',
  'com.hihonor.gamecenter',
  'com.hihonor.gameassistant',
  'com.hihonor.game.kitserver',
  'com.hihonor.wallet',
  'com.hihonor.health',
  'com.hihonor.fitness.healthservice',
  'com.hihonor.hnoffice',
  'com.hihonor.email',
  'com.hihonor.videoeditor',
  'com.hihonor.hnmusicplayer',
  'com.hihonor.hnvideoplayer',
  'com.hihonor.compass',
  'com.hihonor.soundrecorder',
  'com.hihonor.recordassistant',
  'com.hihonor.screenrecorder',
  'com.hihonor.magicavatar',
  'com.hihonor.magictranslate',
  'com.hihonor.lens',
  'com.hihonor.magicvoice',
  'com.hihonor.mirror',
  'com.hihonor.android.remotecontroller',
  'com.hihonor.parallelspace',
  'com.hihonor.livewallpaper.paradise',
  'com.hihonor.hnstartupguide',
  'com.hihonor.android.upgradeguide',
  'com.hihonor.detectrepair',
  'com.hihonor.ridemode',
  'com.hihonor.pcassistant',
  'com.hihonor.android.honorsuite'
)

# Tienda de Honor: solo se desactiva (no se desinstala)
$store = 'com.hihonor.appmarket'

# Nombres "amigables" para apps de terceros conocidas.
# Las que no esten aqui se muestran con su nombre de paquete.
$knownApps = @{
  'com.zhiliaoapp.musically'    = 'TikTok'
  'com.einnovation.temu'         = 'Temu'
  'com.alibaba.aliexpresshd'     = 'AliExpress'
  'com.king.candycrushsaga'      = 'Candy Crush Saga'
  'cn.xender'                    = 'Xender (transferencia)'
  'com.xiaomi.midrop'            = 'Mi Drop (transferencia)'
  'com.mi.android.globalFileexplorer' = 'Mi File Explorer'
  'com.cxinventor.file.explorer'  = 'File Explorer'
  'com.amazon.mShop.android.shopping' = 'Amazon'
  'com.amazon.dee.app'           = 'Amazon Alexa'
  'com.didiglobal.passenger'     = 'DiDi'
  'com.twitter.android'          = 'X (Twitter)'
  'com.facebook.katana'          = 'Facebook'
  'com.facebook.orca'            = 'Messenger'
  'com.whatsapp'                 = 'WhatsApp'
  'com.whatsapp.w4b'             = 'WhatsApp Business'
  'org.telegram.messenger'       = 'Telegram'
  'com.netflix.Speedtest'        = 'Speedtest (Netflix)'
  'com.letyshops'                = 'LetyShops'
  'live.weather.vitality.local.channel.forecast' = 'Clima (basura)'
  'boostvolume.soundbooster.soundamplifier.loudspeaker.increasevolume.soundenhancer.volumebooster' = 'Amplificador volumen (basura)'
  'daily.number.match.free.puzzle' = 'Number Match (juego)'
  'com.flags.quiz.trivia'        = 'Flags Quiz (juego)'
  'com.fly.simulator'            = 'Fly Simulator (juego)'
  'com.fugo.wow'                 = 'Fugo Wow (juego)'
  'net.androgames.level'         = 'Bubble Level'
  'com.makkuzu.simudrone'        = 'Simu Drone'
  'cn.wps.moffice_eng'           = 'WPS Office'
  'com.microsoft.office.outlook' = 'Outlook'
  'com.microsoft.skydrive'       = 'OneDrive'
  'com.microsoft.copilot'        = 'Copilot'
  'com.brave.browser'            = 'Brave'
  'org.mozilla.firefox'          = 'Firefox'
  'ch.protonvpn.android'         = 'ProtonVPN'
  'com.deepseek.chat'            = 'DeepSeek'
  'com.google.android.apps.googleassistant' = 'Google Assistant'
  'com.google.android.apps.photosgo'        = 'Gallery Go'
  'com.google.android.deskclock'  = 'Reloj (Google)'
  'com.google.android.calendar'   = 'Calendario (Google)'
  'com.google.android.contacts'   = 'Contactos (Google)'
  'com.google.android.dialer'     = 'Telefono (Google)'
  'com.google.android.calculator' = 'Calculadora (Google)'
  'com.google.android.apps.nbu.files' = 'Files (Google)'
  'com.google.android.apps.wallpaper' = 'Fondos (Google)'
  'com.google.android.inputmethod.latin' = 'Gboard'
  'com.google.android.apps.chromecast.app' = 'Chromecast'
  'com.google.android.apps.carrier.carrierwifi' = 'Carrier Wi-Fi'
  'com.google.ar.core'           = 'ARCore (Google)'
  'com.google.android.accessibility.switchaccess' = 'Switch Access'
  'com.google.android.safetycore' = 'SafetyCore'
  'com.google.android.apps.adm'  = 'Encontrar mi dispositivo'
  'com.google.android.apps.subscriptions.red' = 'Suscripciones Google'
  'com.bancomer.mbanking'         = 'BBVA'
  'mx.hsbc.hsbcmexico'           = 'HSBC'
  'com.nu.production'            = 'Nu'
  'com.mercadopago.wallet'       = 'Mercado Pago'
  'com.pagopopmobile'            = 'PagoPop'
  'com.paypal.android.p2pmobile' = 'PayPal'
  'org.banxico.dgspim.mobile.codi' = 'CoDi (Banxico)'
  'com.mercadolibre'             = 'Mercado Libre'
  'com.kimovil.app'              = 'Kimovil'
  'thd.mx.ecomm_mobile_android'  = 'Home Depot MX'
  'mx.com.cfe.cfecontigo'        = 'CFE Contigo'
  'com.adobe.scan.android'       = 'Adobe Scan'
  'ai.powerup.stori'             = 'Stori'
  'ru.iptvremote.android.iptv'   = 'IPTV Remote'
  'dji.go.v5'                    = 'DJI GO'
  'com.hikvision.thermalGoogle'  = 'Hikvision Thermal'
  'com.xdiagpro.DiagBaseService' = 'XDiag Base'
  'com.xdiagpro.xdiasft.scanner.vin' = 'XDiag VIN'
  'com.xdiagpro.xdig.pro3S'      = 'XDiag Pro3S'
  'com.xtooltech.XtoolAnyscan'   = 'Xtool AnyScan'
  'com.xtooltech.ANYMOBIL'       = 'Xtool AnyMobil'
  'com.liuzh.deviceinfo'         = 'Device Info'
  'com.mantratech.system.info'   = 'System Info'
  'com.finalwire.aida64'         = 'AIDA64'
  'com.swbinverter'              = 'SWB Inverter'
  'com.parcoapp'                 = 'Parco'
  'mx.com.divox.apps.newww'      = 'Divox'
  'com.app.asssistemovilapp'     = 'Assistemovil'
  'com.ordenaris.bait'           = 'Bait'
  'org.korosoft.notepadpro.android' = 'Notepad Pro'
  'com.lifesoftwarelab.android.incomingcallcontrol' = 'Incoming Call Control'
  'pro.sinric'                   = 'Sinric'
  'com.xm.csee'                  = 'Csee'
  'org.goldprice.app'            = 'Gold Price'
}

# ============================================================
#  Helper: lee la seleccion del usuario (numeros, rangos, all)
# ============================================================
function Read-Selection {
  param([int]$Count)

  $prompt = "Numeros a desinstalar (ej: 1,3,5-8), 'a' = todas, 'q' = cancelar: "
  $sel = (Read-Host $prompt).Trim()

  if ($sel -match '^(q|n|c|cancel|none)$') { return @() }
  if ($sel -match '^(a|all|todas)$') { return 1..$Count }

  $nums = @()
  foreach ($part in ($sel -split ',')) {
    $part = $part.Trim()
    if ($part -match '^(\d+)\s*-\s*(\d+)$') {
      $nums += [int]$Matches[1]..[int]$Matches[2]
    }
    elseif ($part -match '^\d+$') {
      $nums += [int]$part
    }
  }
  return ($nums | Where-Object { $_ -ge 1 -and $_ -le $Count } | Sort-Object -Unique)
}

# ============================================================
#  1) Verificar dispositivo
# ============================================================
Write-Host '=== Verificando dispositivo ADB ===' -ForegroundColor Cyan
& $adb devices

# ============================================================
#  2) Debloat de Honor
# ============================================================
if (-not $SkipHonor) {
  Write-Host ''
  Write-Host '=== Desinstalando bloatware de Honor ===' -ForegroundColor Cyan
  foreach ($p in $honorPackages) {
    Write-Host " - $p" -NoNewline
    Write-Host "  -> $(& $adb shell pm uninstall --user 0 $p)"
  }

  Write-Host ''
  Write-Host '=== Desactivando tienda de Honor ===' -ForegroundColor Cyan
  & $adb shell pm disable-user --user 0 $store
}

# ============================================================
#  3) Menu de apps de terceros
# ============================================================
if (-not $SkipThirdParty) {
  Write-Host ''
  $answer = Read-Host 'Quieres tambien desinstalar apps de terceros? (s/n)'
  if ($answer -match '^(s|si|y|yes)$') {

    # Obtener paquetes de terceros instalados
    $lines = & $adb shell pm list packages -3
    $pkgs = @()
    foreach ($l in $lines) {
      $p = $l -replace '^package:', ''
      if ($p) { $pkgs += $p }
    }
    $pkgs = $pkgs | Sort-Object

    if ($pkgs.Count -eq 0) {
      Write-Host 'No hay apps de terceros instaladas.' -ForegroundColor Yellow
    }
    else {
      Write-Host ''
      Write-Host '=== Apps de terceros instaladas ===' -ForegroundColor Cyan
      for ($i = 0; $i -lt $pkgs.Count; $i++) {
        $p = $pkgs[$i]
        $name = if ($knownApps.ContainsKey($p)) { $knownApps[$p] } else { '' }
        $disp = if ($name) { $name } else { $p }
        Write-Host ("{0,3}. {1,-40} {2}" -f ($i + 1), $disp, $p)
      }

      Write-Host ''
      $sel = Read-Selection -Count $pkgs.Count

      if ($sel.Count -eq 0) {
        Write-Host 'No se desinstalo ninguna app de terceros.' -ForegroundColor Yellow
      }
      else {
        $chosen = @($sel | ForEach-Object { $pkgs[$_ - 1] })
        Write-Host ''
        Write-Host 'Vas a desinstalar:' -ForegroundColor Yellow
        $chosen | ForEach-Object { Write-Host "  - $_" }

        $confirm = Read-Host 'Confirmar? (s/n)'
        if ($confirm -match '^(s|si|y|yes)$') {
          foreach ($p in $chosen) {
            Write-Host " - $p" -NoNewline
            Write-Host "  -> $(& $adb shell pm uninstall --user 0 $p)"
          }
        }
        else {
          Write-Host 'Cancelado.' -ForegroundColor Yellow
        }
      }
    }
  }
}

Write-Host ''
Write-Host 'Listo. Para revertir la basura de Honor ejecuta: .\restore-honor200.ps1' -ForegroundColor Green
