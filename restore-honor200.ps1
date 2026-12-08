# ============================================================
#  Restaurar apps de Honor (revierte debloat-honor200.ps1)
#  Uso:  .\restore-honor200.ps1
# ============================================================
#  Vuelve a habilitar todo lo que quito el script de debloat:
#   - Reinstala las apps desinstaladas con `pm uninstall --user 0`
#   - Reactiva la tienda de Honor
# ============================================================

$ErrorActionPreference = 'Stop'

# Ruta al adb.exe (igual que en el script de debloat)
$adb = 'adb'

$packages = @(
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

$store = 'com.hihonor.appmarket'

Write-Host '=== Restaurando apps de Honor ===' -ForegroundColor Cyan
foreach ($p in $packages) {
  Write-Host " - $p" -NoNewline
  $out = & $adb shell pm install-existing $p
  Write-Host "  -> $out"
}

Write-Host ''
Write-Host '=== Reactivando tienda de Honor ===' -ForegroundColor Cyan
& $adb shell pm enable $store

Write-Host ''
Write-Host 'Restauracion completada.' -ForegroundColor Green
