[CmdletBinding()]
param(
    [Parameter(Position=0)]
    [ValidateSet('status','download','install','open-app','configure-codex','configure-claude-code','print-config')]
    [string]$Action = 'status',
    [Parameter(Position=1)]
    [ValidateSet('local','project','user')]
    [string]$Scope
)
$ErrorActionPreference = 'Stop'
$root = Join-Path $env:ProgramW6432 'Breakdown\App'
$app = Join-Path $root 'Breakdown.exe'
$bridge = Join-Path $root 'Breakdown.McpBridge.exe'
$discovery = Join-Path $env:LOCALAPPDATA 'Breakdown\MCP\local-mcp-server.json'
$supported = [Environment]::OSVersion.Version.Build -ge 26100 -and
    [Runtime.InteropServices.RuntimeInformation]::OSArchitecture -eq 'X64'

function Get-BreakdownInstaller([switch]$Install) {
    $feed = 'https://updates.breakdown.live/v1/updates/latest?platform=windows&arch=x64&channel=stable&app_build=1&helper_protocol=1&install_mode=managed'
    $release = Invoke-RestMethod $feed -MaximumRedirection 0
    $artifact = $release.artifact
    if ($release.channel -ne 'stable' -or $release.platform -ne 'windows' -or
        $artifact.url -cnotmatch '^https://updates\.breakdown\.live/releases/windows/x64/[0-9.]+/[0-9]+/([a-f0-9]{64})-Breakdown-[0-9.]+\.msi$' -or
        $Matches[1] -ne $artifact.sha256) { throw 'Unexpected Windows release metadata.' }
    $folder = New-Item -ItemType Directory -Path (Join-Path $env:LOCALAPPDATA ('Breakdown-Setup-' + [guid]::NewGuid()))
    $path = Join-Path $folder.FullName 'Breakdown.msi'
    Invoke-WebRequest $artifact.url -OutFile $path -MaximumRedirection 0 -UseBasicParsing
    $file = [IO.File]::Open($path, 'Open', 'Read', 'Read')
    try {
        $signature = Get-AuthenticodeSignature -LiteralPath $path
        if ((Get-FileHash -LiteralPath $path).Hash -ne $artifact.sha256 -or $signature.Status -ne 'Valid' -or
            $signature.SignerCertificate.Subject -notmatch '^CN=PeaceCraft LLC, O=PeaceCraft LLC, .*SERIALNUMBER=256513095,') {
            throw 'Windows installer verification failed.'
        }
        if (!$Install) { return $path }
        $result = Start-Process -FilePath "$env:SystemRoot\System32\msiexec.exe" -ArgumentList ('/i "' + $path + '"') -Wait -PassThru
        if ($result.ExitCode -notin 0, 1641, 3010) { throw "Installer exited with code $($result.ExitCode)." }
    } finally { $file.Dispose() }
}

if ($Scope -and $Action -ne 'configure-claude-code') { throw 'Scope applies only to Claude Code.' }
if ($Action -eq 'status') {
    [ordered]@{
        supported = $supported
        installed = (Test-Path -LiteralPath $app -PathType Leaf)
        bridge = (Test-Path -LiteralPath $bridge -PathType Leaf)
        running = [bool](Get-Process -Name Breakdown -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq $app })
        discovery_file = (Test-Path -LiteralPath $discovery -PathType Leaf)
    } | ConvertTo-Json
    return
}
if ($Action -eq 'print-config') {
    @{mcpServers=@{breakdown=@{command=$bridge;args=@()}}} | ConvertTo-Json -Depth 4
    return
}
if (!$supported) { throw 'Windows 11 24H2 or later on x64 is required.' }
switch ($Action) {
    'download' { Get-BreakdownInstaller; return }
    'install' { Get-BreakdownInstaller -Install; return }
    'open-app' { Start-Process -FilePath $app; return }
}
if (!(Test-Path -LiteralPath $bridge -PathType Leaf)) { throw 'Install Breakdown first.' }
if ($Action -eq 'configure-codex') { & codex mcp add breakdown -- $bridge }
elseif ($Scope) { & claude mcp add --scope $Scope breakdown -- $bridge }
else { & claude mcp add breakdown -- $bridge }
if ($LASTEXITCODE) { throw 'MCP configuration failed.' }
