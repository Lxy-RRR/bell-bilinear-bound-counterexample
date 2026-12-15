# PowerShell 7. Run after fetching the pinned dependencies.
[CmdletBinding()]
param([switch] $Clean)
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $false
Push-Location -LiteralPath $PSScriptRoot
try {
    function Invoke-BellCheck {
        param([string]$Exe, [string[]]$Arguments)
        Write-Output ('> ' + $Exe + ' ' + ($Arguments -join ' '))
        $timer = [Diagnostics.Stopwatch]::StartNew()
        & $Exe @Arguments 2>&1 | ForEach-Object { $_.ToString() }
        $code = $LASTEXITCODE
        Write-Output ("exit {0}, {1:N2} s" -f $code,$timer.Elapsed.TotalSeconds)
        if ($code -ne 0) { throw "$Exe failed with exit code $code" }
    }
    Write-Output ([DateTimeOffset]::UtcNow.ToString('u'))
    $files = @('lean-toolchain','lakefile.toml','lake-manifest.json','Bell.lean',
               'Bell/Statement.lean','Bell/Counterexample.lean','Check.lean')
    foreach ($file in $files) {
        $digest = (Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash
        Write-Output "$digest  $file"
    }
    Invoke-BellCheck 'lean' @('--version')
    Invoke-BellCheck 'lake' @('--version')
    Invoke-BellCheck 'git' @('-C','.lake/packages/mathlib','rev-parse','HEAD')
    if ($Clean) {
        $root = (Get-Location).Path
        $buildPath = Join-Path $root '.lake/build'
        foreach ($item in @('.lake','.lake/build')) {
            if (Test-Path -LiteralPath $item) {
                $dir = Get-Item -LiteralPath $item -Force
                if ($dir.Attributes -band [IO.FileAttributes]::ReparsePoint) { throw "Unexpected link at $item" }
            }
        }
        if (Test-Path -LiteralPath $buildPath) {
            if ((Resolve-Path -LiteralPath $buildPath).Path -ne [IO.Path]::GetFullPath($buildPath)) {
                throw 'Unexpected project build directory'
            }
        }
        Invoke-BellCheck 'lake' @('clean','bell')
        if (Test-Path -LiteralPath '.lake/build/lib/lean/Bell/Statement.olean') { throw 'Local clean failed' }
    }
    Invoke-BellCheck 'lake' @('build')
    foreach ($file in @('Bell/Statement.lean','Bell/Counterexample.lean','Check.lean')) {
        Invoke-BellCheck 'lake' @('env','lean','-DwarningAsError=true',$file)
    }
    # Replay one module per process. The root module contains only a re-export.
    $previousThreads = $env:LEAN_NUM_THREADS
    try {
        $env:LEAN_NUM_THREADS = '1'
        foreach ($module in @('Bell.Statement','Bell.Counterexample')) {
            Invoke-BellCheck 'lake' @('env','leanchecker','--verbose',$module)
        }
    } finally {
        $env:LEAN_NUM_THREADS = $previousThreads
    }
    Write-Output ([DateTimeOffset]::UtcNow.ToString('u'))
} finally {
    Pop-Location
}
