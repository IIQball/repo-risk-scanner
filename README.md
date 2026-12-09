# Repo Risk Scanner

Repo Risk Scanner is an offline command-line tool for checking a local project before you open it as a trusted workspace, install dependencies, or run the app. It reports the files worth reviewing, such as a VS Code task that can run on folder open or an npm script that downloads and runs another program. The scanner reads files as text and makes no network requests.

## Install

1. [Download the installer ZIP from the latest release](https://github.com/IIQball/repo-risk-scanner/releases/latest) and extract it.
2. Open a terminal in that folder and run setup for your system.
3. Run `repo-risk-scanner --help` or give the command a project folder to scan. The installer prints the exact path to use if its installation folder is missing from your PATH.

| System or package manager | Setup command |
| --- | --- |
| Windows PowerShell | ` .\install.ps1 ` |
| WinGet for missing Python | ` .\install.ps1 -Method Winget ` |
| Chocolatey for missing Python | ` .\install.ps1 -Method Chocolatey ` |
| Windows npm or pnpm | ` .\install.ps1 -Method Npm ` or ` .\install.ps1 -Method Pnpm ` |
| WSL, Linux, or macOS | `sh ./install.sh` |
| WSL, Linux, or macOS with npm or pnpm | `sh ./install.sh npm` or `sh ./install.sh pnpm` |

Setup tries to obtain Python 3.9 or newer through an available system package manager when needed. npm and pnpm modes use a bundled local tarball and require the selected manager. See the [installer guide](installers/INSTALL.md) for prompts, PATH details, and the portable option.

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
