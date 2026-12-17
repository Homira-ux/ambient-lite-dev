#Requires -Version 7.0
[CmdletBinding()]
param([string]$OutputPath)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$version = ([IO.File]::ReadAllText((Join-Path $root 'VERSION'))).Trim()
if ($version -notmatch '^\d+\.\d+\.\d+(?:-mc\d+\.\d+)?$') {
    throw 'VERSION must contain major.minor.patch, with an optional -mcYEAR.DROP suffix.'
}

if ([string]::IsNullOrWhiteSpace($OutputPath)) {
    $OutputPath = Join-Path $root "dist/Ambient-Lite-$version.zip"
}
$target = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutputPath)
if ([IO.Path]::GetExtension($target) -ine '.zip') {
    throw 'The output path must end with .zip.'
}
if (Test-Path -LiteralPath $target) {
    throw "The output path already exists: $target"
}

$source = Join-Path $root 'shaders'
$files = @(Get-ChildItem -LiteralPath $source -Recurse -File | Sort-Object FullName)
if ($files.Count -eq 0) {
    throw 'No shader resources were found.'
}

[IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($target)) | Out-Null
$temporary = Join-Path ([IO.Path]::GetDirectoryName($target)) ('.pack-' + [guid]::NewGuid().ToString('N') + '.tmp')
try {
    $archive = [IO.Compression.ZipFile]::Open($temporary, [IO.Compression.ZipArchiveMode]::Create)
    try {
        # Git does not store empty folders, so add the vanilla dimension folders explicitly.
        foreach ($dimension in @('world-1', 'world1')) {
            $null = $archive.CreateEntry("shaders/$dimension/")
        }
        foreach ($file in $files) {
            $name = [IO.Path]::GetRelativePath($source, $file.FullName).Replace('\', '/')
            $null = [IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
                $archive, $file.FullName, "shaders/$name", [IO.Compression.CompressionLevel]::Optimal)
        }
    } finally {
        $archive.Dispose()
    }
    [IO.File]::Move($temporary, $target)
} finally {
    if (Test-Path -LiteralPath $temporary) {
        [IO.File]::Delete($temporary)
    }
}

Get-Item -LiteralPath $target
