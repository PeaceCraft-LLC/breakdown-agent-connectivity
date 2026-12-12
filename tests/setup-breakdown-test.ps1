$ErrorActionPreference = 'Stop'
$helper = Join-Path $PSScriptRoot '../skills/breakdown-connectivity/scripts/setup-breakdown.ps1'
$status = & $helper status | ConvertFrom-Json
$config = & $helper print-config | ConvertFrom-Json
$bridge = $config.mcpServers.breakdown
if ($bridge.command -ne (Join-Path $env:ProgramW6432 'Breakdown\App\Breakdown.McpBridge.exe') -or $bridge.args.Count) {
    throw 'Invalid bridge command'
}
if ($status.bridge -ne (Test-Path -LiteralPath $bridge.command -PathType Leaf)) { throw 'Incorrect bridge status' }
function Invoke-RestMethod { return $fixture }
$fixture = @{channel='stable';platform='windows';artifact=@{url='https://example.org/app.msi'}}
try { & $helper download; throw 'Unexpected download' }
catch { if ($_.Exception.Message -ne 'Unexpected Windows release metadata.') { throw } }

$hash = 'a' * 64
$fixture.artifact = @{url="https://updates.breakdown.live/releases/windows/x64/1.2.3/123/$hash-Breakdown-1.2.3.msi";sha256=$hash}
function Invoke-WebRequest { param($OutFile) Set-Content -LiteralPath $OutFile -Value 'fixture' }
function Get-FileHash { @{Hash=$hash} }
function Get-AuthenticodeSignature { @{Status='Valid';SignerCertificate=@{Subject='CN=PeaceCraft LLC, O=PeaceCraft LLC, SERIALNUMBER=256513095, C=US'}} }
$file = & $helper download
if ((Get-Content -LiteralPath $file) -ne 'fixture') { throw 'Expected verified setup fixture' }
Remove-Item -LiteralPath $file
Remove-Item -LiteralPath (Split-Path -Parent $file)
