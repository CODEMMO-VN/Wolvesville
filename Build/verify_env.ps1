$ErrorActionPreference = "Continue"
$Root = Split-Path -Parent $PSScriptRoot
$LogFile = Join-Path $Root "Logs\windows_preflight.log"
New-Item -ItemType Directory -Force -Path (Split-Path $LogFile) | Out-Null

$lines = @()
$lines += "=== SOLSTICE-H WINDOWS PREFLIGHT ==="
$lines += "Timestamp: $(Get-Date -Format o)"
$lines += "OS: $([System.Environment]::OSVersion.VersionString)"
foreach ($tool in @("clang", "clang++", "ld64", "lld-link", "xcodebuild", "codesign", "ldid", "zsign", "dpkg-deb", "git", "python")) {
    $cmd = Get-Command $tool -ErrorAction SilentlyContinue
    if ($cmd) { $lines += "FOUND $tool : $($cmd.Source)" }
    else { $lines += "MISSING $tool" }
}
$lines | Set-Content -Path $LogFile -Encoding UTF8

# Generate SHA256 for all existing Source and Build files
$hashOut = @()
Get-ChildItem -Path (Join-Path $Root "Source"), (Join-Path $Root "Build") -File | Sort-Object FullName | ForEach-Object {
    $h = (Get-FileHash -Path $_.FullName -Algorithm SHA256).Hash.ToLower()
    $rel = $_.FullName.Substring($Root.Length + 1).Replace("\", "/")
    $hashOut += "$h  $rel"
}
$hashOut | Set-Content -Path (Join-Path $Root "Reports\SHA256SUMS.txt") -Encoding UTF8
Get-Content $LogFile
