[CmdletBinding()]
param(
    [string[]]$Worlds,
    [string]$WorldsDir = (Join-Path (Split-Path -Parent $PSScriptRoot) 'worlds'),
    [string]$OutDir = (Join-Path (Split-Path -Parent $PSScriptRoot) 'dist')
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

# 配布 ZIP から除外するファイル名・ディレクトリ名
$ExcludedFileNames = @('session.lock', 'xaeromap.txt')
$ExcludedDirNames  = @('baritone')

if (-not (Test-Path -LiteralPath $WorldsDir)) {
    throw "ワールドフォルダが見つかりません: $WorldsDir"
}

if (-not (Test-Path -LiteralPath $OutDir)) {
    New-Item -ItemType Directory -Path $OutDir | Out-Null
}

$targetDirs = Get-ChildItem -LiteralPath $WorldsDir -Directory | Sort-Object Name
if ($Worlds -and $Worlds.Count -gt 0) {
    $targetDirs = $targetDirs | Where-Object { $Worlds -contains $_.Name }
    if (-not $targetDirs) {
        throw "指定されたワールドが見つかりません: $($Worlds -join ', ')"
    }
}

$results = @()

foreach ($dir in $targetDirs) {
    $worldName = $dir.Name
    $zipPath = Join-Path $OutDir "$worldName.zip"
    if (Test-Path -LiteralPath $zipPath) {
        Remove-Item -LiteralPath $zipPath -Force
    }

    Write-Host "ZIP 作成中: $worldName ..." -ForegroundColor Cyan

    $rootFullPath = $dir.FullName.TrimEnd('\', '/')
    $files = Get-ChildItem -LiteralPath $rootFullPath -Recurse -File -Force

    $zip = [System.IO.Compression.ZipFile]::Open($zipPath, [System.IO.Compression.ZipArchiveMode]::Create)
    try {
        foreach ($file in $files) {
            if ($ExcludedFileNames -contains $file.Name) {
                continue
            }

            $relPath = $file.FullName.Substring($rootFullPath.Length + 1)
            $segments = $relPath -split '[\\/]'
            $skipDir = $false
            for ($i = 0; $i -lt ($segments.Length - 1); $i++) {
                if ($ExcludedDirNames -contains $segments[$i]) {
                    $skipDir = $true
                    break
                }
            }
            if ($skipDir) {
                continue
            }

            $entryName = "$worldName/" + ($relPath -replace '\\', '/')
            # .mca 等の大半は既に圧縮済みのため Fastest を使用して高速化
            [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
                $zip,
                $file.FullName,
                $entryName,
                [System.IO.Compression.CompressionLevel]::Fastest
            ) | Out-Null
        }
    }
    finally {
        $zip.Dispose()
    }

    $zipInfo = Get-Item -LiteralPath $zipPath
    $sizeMB = [math]::Round($zipInfo.Length / 1MB, 2)
    $results += [PSCustomObject]@{
        World  = $worldName
        File   = $zipInfo.Name
        SizeMB = $sizeMB
    }
}

Write-Host ""
Write-Host "=== 生成完了 ($OutDir) ===" -ForegroundColor Green
$results | Format-Table -AutoSize
