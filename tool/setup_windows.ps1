# Configura Flutter + emulador Android para Callejero en Windows, sin abrir Android Studio.
# Uso (PowerShell, desde la carpeta del proyecto):
#   powershell -ExecutionPolicy Bypass -File tool\setup_windows.ps1
$ErrorActionPreference = 'Stop'
$ProjectDir = Split-Path -Parent $PSScriptRoot
$AvdName = 'Callejero_Pixel'
$Api = '35'
$Image = "system-images;android-$Api;google_apis;x86_64"

function Step($msg) { Write-Host "`n==> $msg" -ForegroundColor Cyan }
function Fail($msg) { Write-Host "`nERROR: $msg" -ForegroundColor Red; exit 1 }

# 1. Flutter -----------------------------------------------------------------
Step 'Buscando Flutter'
if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
    if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
        Fail ("No encontré Flutter ni Git. Opción fácil: en VS Code instala la extensión 'Flutter', " +
              "abre la paleta (Ctrl+Shift+P) > 'Flutter: New Project' > 'Download SDK'. Luego vuelve a correr este script.")
    }
    $FlutterDir = 'C:\src\flutter'
    if (-not (Test-Path $FlutterDir)) {
        Step "Descargando Flutter (canal estable) en $FlutterDir. Puede tardar varios minutos"
        New-Item -ItemType Directory -Force -Path 'C:\src' | Out-Null
        git clone https://github.com/flutter/flutter.git -b stable $FlutterDir
    }
    $userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
    if ($userPath -notlike "*$FlutterDir\bin*") {
        [Environment]::SetEnvironmentVariable('Path', "$userPath;$FlutterDir\bin", 'User')
    }
    $env:Path += ";$FlutterDir\bin"
}
flutter --version

# 2. Android SDK ---------------------------------------------------------------
Step 'Buscando el SDK de Android'
$Sdk = @($env:ANDROID_HOME, $env:ANDROID_SDK_ROOT, "$env:LOCALAPPDATA\Android\Sdk") |
    Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1
if (-not $Sdk) {
    Fail ("No encontré el SDK de Android. Abre Android Studio una vez (o instálalo) y completa el asistente inicial; " +
          "eso descarga el SDK en $env:LOCALAPPDATA\Android\Sdk. Luego vuelve a correr este script.")
}
Write-Host "SDK: $Sdk"
[Environment]::SetEnvironmentVariable('ANDROID_HOME', $Sdk, 'User')
$env:ANDROID_HOME = $Sdk

$SdkManager = "$Sdk\cmdline-tools\latest\bin\sdkmanager.bat"
$AvdManager = "$Sdk\cmdline-tools\latest\bin\avdmanager.bat"
if (-not (Test-Path $SdkManager)) {
    Fail ("Falta 'Android SDK Command-line Tools'. En Android Studio: More Actions > SDK Manager > pestaña SDK Tools > " +
          "marca 'Android SDK Command-line Tools (latest)' > Apply. Luego vuelve a correr este script.")
}

flutter config --android-sdk $Sdk | Out-Null

# 3. Paquetes del emulador -------------------------------------------------------
Step 'Aceptando licencias de Android (responde y / yes si pregunta)'
flutter doctor --android-licenses

Step "Instalando emulador e imagen de Android $Api (unos 2 GB la primera vez)"
& $SdkManager 'platform-tools' 'emulator' "platforms;android-$Api" $Image

# 4. Crear el dispositivo virtual --------------------------------------------------
Step "Creando el emulador $AvdName"
$existing = & "$Sdk\emulator\emulator.exe" -list-avds
if ($existing -notcontains $AvdName) {
    'no' | & $AvdManager create avd -n $AvdName -k $Image -d 'pixel_7' --force
} else {
    Write-Host 'Ya existe; lo reutilizo.'
}

# 5. Preparar el proyecto ------------------------------------------------------------
Step 'Preparando el proyecto (android/ y web/)'
Set-Location $ProjectDir
flutter create --org co.elanden --project-name callejero --platforms android,web .

$Manifest = Join-Path $ProjectDir 'android\app\src\main\AndroidManifest.xml'
$xml = Get-Content -Raw $Manifest
if ($xml -notmatch 'android.permission.INTERNET') {
    $xml = $xml -replace '(<manifest xmlns:android="http://schemas.android.com/apk/res/android">)',
        "`$1`r`n    <uses-permission android:name=`"android.permission.INTERNET`"/>"
}
$xml = $xml -replace 'android:label="callejero"', 'android:label="Callejero"'
if ($xml -notmatch 'android:scheme="https"') {
    $xml = $xml -replace '</manifest>',
        "    <queries>`r`n        <intent>`r`n            <action android:name=`"android.intent.action.VIEW`"/>`r`n            <data android:scheme=`"https`"/>`r`n        </intent>`r`n    </queries>`r`n</manifest>"
}
[IO.File]::WriteAllText($Manifest, $xml)  # UTF-8 sin BOM

flutter pub get

# 6. Extensión de VS Code --------------------------------------------------------
if (Get-Command code -ErrorAction SilentlyContinue) {
    Step 'Instalando la extensión Flutter en VS Code'
    code --install-extension Dart-Code.flutter
}

# 7. Revisión final -------------------------------------------------------------------
Step 'Revisión (flutter doctor)'
flutter doctor

Step "Abriendo el emulador $AvdName"
flutter emulators --launch $AvdName

Write-Host "`nListo. En VS Code abre esta carpeta y presiona F5 (elige 'Callejero · emulador Android')." -ForegroundColor Green
Write-Host "Si el emulador va muy lento, activa 'Plataforma del hipervisor de Windows' en 'Activar o desactivar las características de Windows' y reinicia." -ForegroundColor Yellow
