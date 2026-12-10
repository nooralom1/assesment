$ErrorActionPreference = 'Stop'
function Run-Step {
    param([scriptblock]$Command)
    & $Command
    if ($LASTEXITCODE -ne 0) { throw "Command failed with exit code $LASTEXITCODE" }
}
Set-Location (Join-Path $PSScriptRoot '..')
Run-Step { flutter pub get }
Run-Step { dart run build_runner build --delete-conflicting-outputs }
Run-Step { dart format lib test }
Run-Step { flutter analyze }
Run-Step { flutter test }
