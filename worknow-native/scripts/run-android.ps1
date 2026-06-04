# Picks JDK 17+ for Gradle (Gradle 9 requires JVM 17+). Then runs expo run:android.
$ErrorActionPreference = 'Stop'

function Test-JdkVersion([string]$JavaHome) {
  $java = Join-Path $JavaHome 'bin\java.exe'
  if (-not (Test-Path $java)) { return 0 }
  $ver = & $java -version 2>&1 | Out-String
  if ($ver -match 'version "(\d+)') { return [int]$Matches[1] }
  return 0
}

function Find-Jdk17Plus {
  $candidates = @()
  if ($env:JAVA_HOME) { $candidates += $env:JAVA_HOME.TrimEnd('\') }

  $studioJbr = 'C:\Program Files\Android\Android Studio\jbr'
  if (Test-Path $studioJbr) { $candidates += $studioJbr }

  foreach ($base in @(
      'C:\Program Files\Eclipse Adoptium',
      'C:\Program Files\Microsoft',
      'C:\Program Files\Java',
      'C:\Program Files\Amazon Corretto'
    )) {
    if (-not (Test-Path $base)) { continue }
    Get-ChildItem $base -Directory -ErrorAction SilentlyContinue | ForEach-Object { $candidates += $_.FullName }
  }

  foreach ($p in $candidates | Select-Object -Unique) {
    if (-not $p) { continue }
    $major = Test-JdkVersion $p
    if ($major -ge 17) { return $p }
  }
  return $null
}

$jdk = Find-Jdk17Plus
if (-not $jdk) {
  Write-Host @"
No JDK 17+ found.

Install one of:
  - Android Studio (uses bundled JDK at: C:\Program Files\Android\Android Studio\jbr)
  - Temurin 17: https://adoptium.net/
  - Microsoft Build of OpenJDK 17: https://learn.microsoft.com/java/openjdk/download

Then either:
  1) Set JAVA_HOME to that JDK folder (must contain bin\java.exe), or
  2) Re-run this script after installing Android Studio.
"@
  exit 1
}

Write-Host "Using JAVA_HOME=$jdk"
$env:JAVA_HOME = $jdk
$env:PATH = "$(Join-Path $jdk 'bin');$env:PATH"

Set-Location (Join-Path $PSScriptRoot '..')
npx expo run:android @args
