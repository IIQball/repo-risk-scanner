param(
    [ValidateSet('Auto', 'Winget', 'Chocolatey', 'Npm', 'Pnpm')]
    [string]$Method = 'Auto',
    [ValidateSet('Auto', 'Winget', 'Chocolatey')]
    [string]$PythonInstaller = 'Auto'
)
$ErrorActionPreference = 'Stop'

function Find-Python {
    $candidates = @(
        @{ Name = 'py.exe'; Flags = @('-3') },
        @{ Name = 'python.exe'; Flags = @() }
    )
    $pythonRoots = @("$env:LOCALAPPDATA\Programs\Python", $env:ChocolateyToolsLocation, 'C:\tools', "$env:SystemDrive\", $env:ProgramFiles)
    foreach ($root in $pythonRoots) {
        if ($root -and (Test-Path -LiteralPath $root)) {
            foreach ($directory in (Get-ChildItem -LiteralPath $root -Directory -Filter 'Python*')) {
                $binary = Join-Path $directory.FullName 'python.exe'
                if (Test-Path -LiteralPath $binary -PathType Leaf) {
                    $candidates += @{ Name = $binary; Flags = @() }
                }
            }
        }
    }
    foreach ($candidate in $candidates) {
        $command = Get-Command $candidate.Name -CommandType Application -ErrorAction SilentlyContinue
        if (!$command -or $command.Source -like '*\Microsoft\WindowsApps\python.exe') { continue }
        $flags = $candidate.Flags
        & $command.Source @flags -I -c 'import sys; raise SystemExit(sys.version_info < (3, 9))'
        if ($LASTEXITCODE -eq 0) { return @{ Path = $command.Source; Flags = $flags } }
    }
    return $null
}

function Invoke-Checked([string]$Command, [string[]]$Arguments) {
    & $Command @Arguments
    if ($LASTEXITCODE -ne 0) { throw "$Command failed (exit $LASTEXITCODE)." }
}

if ($Method -eq 'Npm' -or $Method -eq 'Pnpm') {
    $manager = Get-Command "$Method.cmd" -CommandType Application -ErrorAction Stop
}
$python = Find-Python
if (!$python) {
    if ($Method -in @('Winget', 'Chocolatey')) { $PythonInstaller = $Method }
    if ($PythonInstaller -eq 'Auto') {
        if (Get-Command winget.exe -ErrorAction SilentlyContinue) { $PythonInstaller = 'Winget' }
        elseif (Get-Command choco.exe -ErrorAction SilentlyContinue) { $PythonInstaller = 'Chocolatey' }
        else { throw 'Install Python 3.9 or newer, WinGet, or Chocolatey and run setup again.' }
    }
    if ($PythonInstaller -eq 'Winget') {
        Invoke-Checked 'winget.exe' @('install', '--id', 'Python.Python.3.13', '--exact', '--source', 'winget', '--scope', 'user')
    } else {
        Invoke-Checked 'choco.exe' @('install', 'python313', '--yes', '--source', 'https://community.chocolatey.org/api/v2/')
    }
    $env:Path = "$env:Path;$([Environment]::GetEnvironmentVariable('Path', 'Machine'));$([Environment]::GetEnvironmentVariable('Path', 'User'))"
    $python = Find-Python
    if (!$python) { throw 'Python was installed but could not be located. Reopen PowerShell and run setup again.' }
}

if ($Method -in @('Npm', 'Pnpm')) {
    $package = Join-Path $PSScriptRoot 'repobeak.tgz'
    if ($Method -eq 'Npm') {
        Invoke-Checked $manager.Source @('install', '--global', '--ignore-scripts', $package)
    } else {
        Invoke-Checked $manager.Source @('add', '--global', '--ignore-scripts', $package)
    }
    $launch = (Get-Command repobeak.cmd -CommandType Application -ErrorAction Stop).Source
} else {
    $installDir = Join-Path $env:LOCALAPPDATA 'RepoRiskScanner'
    New-Item -ItemType Directory -Path $installDir -Force | Out-Null
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'repobeak.pyz') -Destination $installDir -Force
    $launch = Join-Path $installDir 'repobeak.cmd'
    $flags = $python.Flags -join ' '
    $pythonPath = $python.Path.Replace('%', '%%')
    $wrapper = "@echo off`r`n`"$pythonPath`" $flags -I `"%~dp0repobeak.pyz`" %*`r`n"
    [IO.File]::WriteAllText($launch, $wrapper, [Text.Encoding]::Default)
    [IO.File]::WriteAllText((Join-Path $installDir 'repo-risk-scanner.cmd'), $wrapper, [Text.Encoding]::Default)
    $userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
    if (($userPath -split ';') -notcontains $installDir) {
        $updatedPath = (@($userPath, $installDir) | Where-Object { $_ }) -join ';'
        [Environment]::SetEnvironmentVariable('Path', $updatedPath, 'User')
    }
    $env:Path = "$installDir;$env:Path"
    Write-Host 'Open a new terminal for the short repobeak command.'
}
Invoke-Checked $launch @('--self-test')
Write-Host ('Ready. Run & "{0}" "C:\path\to\project"' -f $launch)
