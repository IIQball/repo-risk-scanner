# Repo Risk Scanner

Repo Risk Scanner is an offline command-line tool for checking a local project before you open it as a trusted workspace, install dependencies, or run the app. It reports the files worth reviewing, such as a VS Code task that can run on folder open or an npm script that downloads and runs another program. The scanner reads files as text and makes no network requests.

## Quick install

Use the command for your system. It downloads the launcher from this project's public GitHub release. The launcher downloads and verifies the release bundle before running setup. No Git clone or manual ZIP extraction is needed.

### WSL, Linux, or macOS

```shell
(p=$(mktemp) && trap 'rm -f -- "$p"' EXIT && curl -qfsSL "https://github.com/IIQball/repo-risk-scanner/releases/latest/download/setup.sh" -o "$p" && sh "$p")
```

### Windows PowerShell

```powershell
& { $p = Join-Path $env:TEMP ("rrs-" + [guid]::NewGuid() + ".ps1"); try { Invoke-WebRequest -UseBasicParsing "https://github.com/IIQball/repo-risk-scanner/releases/latest/download/setup.ps1" -OutFile $p -ErrorAction Stop; & $p } finally { Remove-Item -LiteralPath $p -Force -ErrorAction SilentlyContinue } }
```

For npm, pnpm, WinGet, and Chocolatey commands, see the [online installer guide](installers/ONLINE.md). A [download-and-extract option](installers/INSTALL.md) is also available.

## Scan a project

```text
repo-risk-scanner "/path/to/project"
repo-risk-scanner --help
repo-risk-scanner --version
repo-risk-scanner --self-test
```

On Windows, replace the example path with a Windows path such as `C:\Users\you\Downloads\project`.

| Result | Meaning |
| --- | --- |
| `HIGH` | Stop and inspect the finding before installing or running the project. |
| `REVIEW FIRST` | Review flagged or skipped files. Ordinary setup scripts can trigger this result. |
| `NO MATCHES` | The checked files matched none of the rules. Install safety remains unverified. |

## Coverage

The scanner focuses on VS Code task automation, npm install and startup scripts, custom npm registries, and selected suspicious patterns in JavaScript, TypeScript, Python, and shell scripts. It reports skipped eligible files, excludes dependency directories such as `node_modules`, and limits individual reads to 2 MiB. It uses neither a dependency advisory database nor runtime analysis. Unchecked languages, binaries, and remotely loaded code remain outside its coverage.

## Build from source

The scanner itself needs only Python. Building the release ZIP also requires npm to pack the shared npm/pnpm installer.

```sh
python3 -I repo_risk_scan.py --self-test
python3 -I installers/build-installers.py /path/to/output
```

## License

[MIT](LICENSE)
