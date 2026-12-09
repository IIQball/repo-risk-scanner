# Install from the command line

Pick one command and run it in the indicated shell. Each command downloads a launcher from the public GitHub release. The launcher checks the installer ZIP against the SHA-256 embedded at build time before extracting and running it.

Unix commands need curl, unzip, and either sha256sum or shasum. On Windows, execution follows your existing PowerShell policy. See the [portable and manually downloaded options](INSTALL.md) if you cannot run the setup script.

## Short install for npm and pnpm

With Node.js and Python 3.9 or newer already installed, choose one global install command:

```sh
npm i -g https://github.com/IIQball/repobeak/releases/latest/download/repobeak.tgz
pnpm add -g https://github.com/IIQball/repobeak/releases/latest/download/repobeak.tgz
```

These commands use the public GitHub release package. The npm and pnpm files have no install hooks. If you previously installed the scoped `@iiqball/repo-risk-scanner` package globally, uninstall that package with the same package manager before switching. RepoBeak supplies the old `repo-risk-scanner` command as an alias.

## WSL, Linux, or macOS

### Direct install

```sh
(p=$(mktemp) && trap 'rm -f -- "$p"' EXIT && curl -qfsSL "https://github.com/IIQball/repobeak/releases/latest/download/setup.sh" -o "$p" && sh "$p")
```

### npm

```sh
(p=$(mktemp) && trap 'rm -f -- "$p"' EXIT && curl -qfsSL "https://github.com/IIQball/repobeak/releases/latest/download/setup.sh" -o "$p" && sh "$p" npm)
```

### pnpm

```sh
(p=$(mktemp) && trap 'rm -f -- "$p"' EXIT && curl -qfsSL "https://github.com/IIQball/repobeak/releases/latest/download/setup.sh" -o "$p" && sh "$p" pnpm)
```

## Windows PowerShell

### Automatic setup

```powershell
& { $p = Join-Path $env:TEMP ("rrs-" + [guid]::NewGuid() + ".ps1"); try { Invoke-WebRequest -UseBasicParsing "https://github.com/IIQball/repobeak/releases/latest/download/setup.ps1" -OutFile $p -ErrorAction Stop; & $p } finally { Remove-Item -LiteralPath $p -Force -ErrorAction SilentlyContinue } }
```

### WinGet

```powershell
& { $p = Join-Path $env:TEMP ("rrs-" + [guid]::NewGuid() + ".ps1"); try { Invoke-WebRequest -UseBasicParsing "https://github.com/IIQball/repobeak/releases/latest/download/setup.ps1" -OutFile $p -ErrorAction Stop; & $p -Method Winget } finally { Remove-Item -LiteralPath $p -Force -ErrorAction SilentlyContinue } }
```

### Chocolatey

```powershell
& { $p = Join-Path $env:TEMP ("rrs-" + [guid]::NewGuid() + ".ps1"); try { Invoke-WebRequest -UseBasicParsing "https://github.com/IIQball/repobeak/releases/latest/download/setup.ps1" -OutFile $p -ErrorAction Stop; & $p -Method Chocolatey } finally { Remove-Item -LiteralPath $p -Force -ErrorAction SilentlyContinue } }
```

### npm on Windows

```powershell
& { $p = Join-Path $env:TEMP ("rrs-" + [guid]::NewGuid() + ".ps1"); try { Invoke-WebRequest -UseBasicParsing "https://github.com/IIQball/repobeak/releases/latest/download/setup.ps1" -OutFile $p -ErrorAction Stop; & $p -Method Npm } finally { Remove-Item -LiteralPath $p -Force -ErrorAction SilentlyContinue } }
```

### pnpm on Windows

```powershell
& { $p = Join-Path $env:TEMP ("rrs-" + [guid]::NewGuid() + ".ps1"); try { Invoke-WebRequest -UseBasicParsing "https://github.com/IIQball/repobeak/releases/latest/download/setup.ps1" -OutFile $p -ErrorAction Stop; & $p -Method Pnpm } finally { Remove-Item -LiteralPath $p -Force -ErrorAction SilentlyContinue } }
```

## After setup

Run `repobeak --help` or `repobeak https://github.com/OWNER/REPO`. The installer also prints the exact command for your computer.

The npm and pnpm options install the scanner from the tarball in the release bundle and require npm or pnpm to be configured. The WinGet and Chocolatey options use that manager to obtain Python when needed. The scanner comes from GitHub. On Unix, the direct installer uses the available system package manager for Python, including Homebrew, APT, DNF, pacman, or Zypper.
