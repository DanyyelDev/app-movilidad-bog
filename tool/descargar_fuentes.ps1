# Descarga las fuentes de la guía en assets/fonts (archivos .ttf estáticos).
# Uso (desde la carpeta del proyecto):
#   powershell -ExecutionPolicy Bypass -File tool\descargar_fuentes.ps1
$ErrorActionPreference = 'Stop'
$familias = @('Montserrat', 'Work Sans', 'Barlow Condensed', 'Baloo 2')
$destino = Join-Path $PSScriptRoot '..\assets\fonts'
New-Item -ItemType Directory -Force -Path $destino | Out-Null

foreach ($f in $familias) {
  Write-Host "Descargando $f..."
  $url = 'https://fonts.google.com/download/list?family=' + [uri]::EscapeDataString($f)
  $raw = (Invoke-WebRequest -Uri $url -UseBasicParsing).Content
  # La respuesta empieza con ")]}'" antes del JSON.
  $json = $raw.Substring($raw.IndexOf('{')) | ConvertFrom-Json
  $n = 0
  foreach ($ref in $json.manifest.fileRefs) {
    $nombre = Split-Path $ref.filename -Leaf
    # Solo estáticos (Nombre-Peso.ttf); se omiten las variables "[wght]".
    if ($nombre -like '*.ttf' -and $nombre -notlike '*[[]*') {
      Invoke-WebRequest -Uri $ref.url -OutFile (Join-Path $destino $nombre) -UseBasicParsing
      $n++
    }
  }
  # Licencia OFL de cada familia.
  foreach ($file in $json.manifest.files) {
    if ($file.filename -like '*OFL*') {
      $lic = Join-Path $destino ("OFL-" + ($f -replace ' ', '') + ".txt")
      Set-Content -Path $lic -Value $file.contents -Encoding UTF8
    }
  }
  Write-Host "  $n archivos"
}
Write-Host "Listo. Ejecuta: flutter pub get"
