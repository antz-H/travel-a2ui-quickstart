param(
    [ValidateSet('react', 'flutter', 'both')]
    [string]$Client = 'react',

    [ValidateRange(1, 65535)]
    [int]$Port = 8080
)

$ErrorActionPreference = 'Stop'
$sampleRoot = Split-Path -Parent $PSScriptRoot
$wantsReact = $Client -in @('react', 'both')
$wantsFlutter = $Client -in @('flutter', 'both')

function Invoke-Checked([string]$Program, [string[]]$ProgramArgs) {
    & $Program @ProgramArgs
    if ($LASTEXITCODE -ne 0) {
        throw "$Program exited with code $LASTEXITCODE."
    }
}

$pythonCommand = (Get-Command python.exe -CommandType Application -ErrorAction Stop | Select-Object -First 1).Source
Invoke-Checked $pythonCommand @('-c', 'import sys; sys.exit(0 if sys.version_info >= (3, 11) else "Python 3.11 or newer is required.")')
if ($wantsReact) {
    $npm = (Get-Command npm.cmd -CommandType Application -ErrorAction Stop | Select-Object -First 1).Source
}
if ($wantsFlutter) {
    $flutter = (Get-Command flutter.bat -CommandType Application -ErrorAction Stop | Select-Object -First 1).Source
}

Push-Location -LiteralPath $sampleRoot
try {
    Write-Host 'Setting up the Python server...'
    $python = Join-Path $sampleRoot '.venv/Scripts/python.exe'
    if (-not (Test-Path -LiteralPath $python -PathType Leaf)) {
        Invoke-Checked $pythonCommand @('-m', 'venv', '.venv')
    }
    Invoke-Checked $python @('-m', 'pip', 'install', '-r', 'apps/server/requirements.lock')
    Invoke-Checked $python @('-m', 'pip', 'install', '--no-deps', '-e', 'apps/server')

    if ($wantsReact) {
        Write-Host 'Building React...'
        Invoke-Checked $npm @('ci', '--no-fund', '--no-audit')
        Invoke-Checked $npm @('run', 'build')
        Write-Host "React:   http://127.0.0.1:$Port/"
    }

    if ($wantsFlutter) {
        Write-Host 'Building Flutter...'
        Push-Location -LiteralPath 'apps/flutter'
        try {
            Invoke-Checked $flutter @('pub', 'get')
            Invoke-Checked $flutter @('build', 'web', '--release', '--base-href=/flutter/')
        } finally {
            Pop-Location
        }
        Write-Host "Flutter: http://127.0.0.1:$Port/flutter/"
    }

    Write-Host 'Press Ctrl+C to stop the server.'
    Invoke-Checked $python @('-m', 'uvicorn', 'travel_a2ui.doors.http:app', '--host', '127.0.0.1', '--port', [string]$Port, '--app-dir', 'apps/server/src')
} finally {
    Pop-Location
}
