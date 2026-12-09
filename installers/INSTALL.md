# Install Repo Risk Scanner

Download and extract the installer ZIP from GitHub Releases. Anyone can download the public release. You can also receive the ZIP directly. Keep its files together.

## Windows

Open PowerShell in the extracted folder. Run one of these commands:

| Setup | Command |
| --- | --- |
| Automatic | ` .\install.ps1 ` |
| Use WinGet for Python, if needed | ` .\install.ps1 -Method Winget ` |
| Use Chocolatey for Python, if needed | ` .\install.ps1 -Method Chocolatey ` |
| Install the scanner through npm | ` .\install.ps1 -Method Npm ` |
| Install the scanner through pnpm | ` .\install.ps1 -Method Pnpm ` |

The first three options install the scanner into your Windows user account. WinGet and Chocolatey supply Python when it is missing. Chocolatey dependency installation may need an elevated terminal. npm and pnpm require their respective command to already be installed and configured for global packages. With those modes, add `-PythonInstaller Winget` or `-PythonInstaller Chocolatey` to choose how a missing Python is installed.

For a public GitHub repository, run `repo-risk-scanner https://github.com/OWNER/REPO`. For a local folder, open a new terminal and run `repo-risk-scanner "C:\path\to\project"`. Setup also prints the full command to run immediately.

## WSL, Linux, or macOS

Open a terminal in the extracted folder. Choose one:

```sh
sh ./install.sh          # Direct user install
sh ./install.sh npm      # Use installed npm
sh ./install.sh pnpm     # Use installed pnpm
```

Setup checks for Python 3.9 or newer. If needed it uses Homebrew, APT, DNF, pacman, or Zypper. The package manager may ask for your password or confirmation. The scanner installs under `~/.local`. Run `~/.local/bin/repo-risk-scanner "/path/to/project"` immediately. If `~/.local/bin` is already on your PATH, the shorter `repo-risk-scanner` command works too.

## Portable option

If you already have Python, run the included `repo-risk-scanner.pyz` with `python3 -I` on Unix or `py -I` on Windows. No installation is required.

The npm tarball is bundled in the ZIP and has no install hooks. With Python already available, it can also be installed with `npm install --global ./repo-risk-scanner.tgz` or `pnpm add --global ./repo-risk-scanner.tgz`. These commands use the local file. WinGet and Chocolatey are used to obtain Python and do not install the scanner from a public catalog.
