[CmdletBinding()]
param(
    [string]$OutputDir,
    [string]$Id,
    [switch]$List,
    [uri]$Proxy
)
$ErrorActionPreference = 'Stop'
if (!$OutputDir) { $OutputDir = Join-Path $PSScriptRoot 'Downloads' }
Add-Type -AssemblyName System.IO.Compression.FileSystem
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$modules = Get-Content -LiteralPath "$PSScriptRoot\modules.json" -Raw | ConvertFrom-Json
if ($Id) {
    $modules = @($modules | Where-Object { $_.id -eq $Id })
    if (!$modules.Count) { throw "Unknown module: $Id. Use -List." }
}
if ($List) { $modules | Select-Object id,downloadSize; return }

function Test-PackageFile($Path, $Package) {
    if ((Get-Item -LiteralPath $Path).Length -ne $Package.downloadSize) {
        throw "Unexpected file size: $Path"
    }
    if ($Package.integrity) {
        $algorithm, $expected = $Package.integrity -split '-', 2
        if ($algorithm -eq 'sha384') {
            $expected = [BitConverter]::ToString([Convert]::FromBase64String($expected)).Replace('-', '')
        }
        if ((Get-FileHash -LiteralPath $Path -Algorithm $algorithm).Hash -ne $expected) {
            throw "Checksum mismatch: $Path"
        }
    }
    if ($Path.EndsWith('.zip')) {
        $zip = [IO.Compression.ZipFile]::OpenRead($Path)
        try { if (!$zip.Entries.Count) { throw "Empty archive: $Path" } }
        finally { $zip.Dispose() }
    } else {
        $signature = Get-AuthenticodeSignature -LiteralPath $Path
        if ($signature.Status -ne 'Valid' -or $signature.SignerCertificate.Subject -notmatch 'Unity Technologies') {
            throw "Cannot verify Unity installer signature: $Path"
        }
    }
}

$folder = [IO.Directory]::CreateDirectory($OutputDir).FullName
$failed = @()
foreach ($package in $modules) {
    $url = [uri]$package.downloadUrl
    if ($url.Scheme -ne 'https' -or $url.Host -notin 'download.unity3d.com','dl.google.com') {
        throw "Unexpected source: $url"
    }
    $name = [IO.Path]::GetFileName($url.AbsolutePath)
    $file = Join-Path $folder $name
    try {
        if (Test-Path -LiteralPath $file) {
            Test-PackageFile $file $package
            Write-Host "Already verified: $name"
            continue
        }
        for ($attempt = 1; $attempt -le 3; $attempt++) {
            $temp = Join-Path $folder ("{0}.partial-{1}" -f [guid]::NewGuid(), $name)
            $client = New-Object Net.WebClient
            if ($Proxy) { $client.Proxy = New-Object Net.WebProxy($Proxy) }
            try {
                Write-Host "Downloading $name (attempt $attempt/3)"
                $client.DownloadFile($url, $temp)
                Test-PackageFile $temp $package
                [IO.File]::Move($temp, $file)
                Write-Host "Verified: $name"
                break
            } catch {
                if ($attempt -eq 3) { throw }
                Write-Warning $_.Exception.Message
                Start-Sleep -Seconds 3
            } finally {
                $client.Dispose()
                if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp }
            }
        }
    } catch {
        Write-Warning $_.Exception.Message
        $failed += $name
    }
}
if ($failed.Count) { throw "Failed: $($failed -join ', '). Check network and move any invalid files aside before retrying." }
Write-Host "Done: $folder"
