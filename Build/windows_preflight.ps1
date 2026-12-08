$ErrorActionPreference = "Continue"
$Root = Split-Path -Parent $PSScriptRoot
$LogFile = Join-Path $Root "Logs\windows_preflight_matrix.log"
New-Item -ItemType Directory -Force -Path (Split-Path $LogFile) | Out-Null

$tools = @(
    @{ Name = "PowerShell"; Cmd = "powershell"; Required = "Yes (Windows)"; VerArg = "-NoProfile -Command `$PSVersionTable.PSVersion.ToString()" },
    @{ Name = "Python"; Cmd = "python"; Required = "Yes (Tests/Audit)"; VerArg = "--version" },
    @{ Name = "Git"; Cmd = "git"; Required = "Optional"; VerArg = "--version" },
    @{ Name = ".NET SDK"; Cmd = "dotnet"; Required = "Optional (C#)"; VerArg = "--version" },
    @{ Name = "Unity Editor"; Cmd = "Unity.exe"; Required = "Optional (C# only)"; VerArg = "" },
    @{ Name = "clang"; Cmd = "clang"; Required = "Yes (iOS dylib)"; VerArg = "--version" },
    @{ Name = "CMake"; Cmd = "cmake"; Required = "Optional"; VerArg = "--version" },
    @{ Name = "Ninja"; Cmd = "ninja"; Required = "Optional"; VerArg = "--version" }
)

$rows = @("| Tool | Required | Found | Version | Status |", "|---|---|---|---|---|")
foreach ($t in $tools) {
    $c = Get-Command $t.Cmd -ErrorAction SilentlyContinue
    if ($c) {
        $ver = "Found"
        if ($t.VerArg) {
            try { $ver = ((& $c.Source ($t.VerArg -split " ") 2>&1) | Select-Object -First 1).ToString().Trim() } catch {}
        }
        $rows += "| $($t.Name) | $($t.Required) | Yes | $ver | PASS |"
    } else {
        $st = if ($t.Required -like "Yes*") { "BLOCKED" } else { "MISSING (Optional)" }
        $rows += "| $($t.Name) | $($t.Required) | No | N/A | $st |"
    }
}
$rows | Set-Content -Path $LogFile -Encoding UTF8
$rows
