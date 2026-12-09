<p align="center">
  <img src="skills/repobeak/assets/repobeak.png" alt="RepoBeak nuthatch pointing to an amber finding" width="220">
</p>

<h1 align="center">RepoBeak</h1>

<p align="center"><strong>See what runs before you install.</strong></p>

<p align="center">
  <a href="#install-the-agent-skill">Agent skill</a> ·
  <a href="#what-a-report-looks-like">Example report</a> ·
  <a href="#quick-install">CLI install</a> ·
  <a href="#coverage">Coverage</a>
</p>

RepoBeak is a command-line tool for checking a local project or public GitHub repository before you open it as a trusted workspace, install dependencies, or run the app. It reports the files worth reviewing, such as a VS Code task that can run on folder open or an npm script that downloads and runs another program. The scanner reads files as text. A local-folder scan is offline, and a GitHub URL scan fetches a source snapshot.

## Why RepoBeak?

A beak lets a bird pick through things a piece at a time. RepoBeak inspects the files a project may run during setup and points you to the ones worth reviewing. Trust starts with something you can inspect.

## Install the agent skill

Choose your agent below. These commands install the skill for your user account. The skill bundles the scanner and needs Python 3.9+ where your agent runs. The `npx skills` installer itself requires Node.js 22.20+.

| Agent | Install globally | Invoke in the agent |
| --- | --- | --- |
| Claude Code | `npx skills add IIQball/repobeak -g --skill repobeak -a claude-code` | `/repobeak <target>` |
| Codex | `npx skills add IIQball/repobeak -g --skill repobeak -a codex` | `$repobeak <target>` or select it in `/skills` |
| Cursor | `npx skills add IIQball/repobeak -g --skill repobeak -a cursor` | Select RepoBeak from the slash menu or ask for it |
| GitHub Copilot CLI | `npx skills add IIQball/repobeak -g --skill repobeak -a github-copilot` | Ask Copilot to use `/repobeak` on the target |
| Gemini CLI | `npx skills add IIQball/repobeak -g --skill repobeak -a gemini-cli` | Ask it to use the RepoBeak skill |
| OpenCode | `npx skills add IIQball/repobeak -g --skill repobeak -a opencode` | Ask it to use the RepoBeak skill |

For another compatible agent, run `npx skills add IIQball/repobeak -g --skill repobeak` and select your agent, or extract the [skill ZIP](https://github.com/IIQball/repobeak/releases/latest/download/repobeak-skill.zip) and place its `repobeak` folder in your agent's skill directory. [Supported agent IDs and skill folders](https://github.com/vercel-labs/skills/blob/main/docs/agents.md)

Try asking your agent to **use RepoBeak to scan `https://github.com/OWNER/REPO` before installing it**. Replace that example URL with your own repository. A local folder also works. GitHub scans fetch a temporary snapshot, and local scans stay offline.

## What a report looks like

**🔴 STOP** · 3 files scanned · 1 high · 1 review · 1 skipped

| # | Severity | File | What was found | What to check |
| --- | --- | --- | --- | --- |
| 1 | 🔴 HIGH | `package.json` | A setup script sends downloaded content to a shell. | Read the script before running the install. |
| 2 | 🟠 REVIEW | `.vscode/tasks.json` | A task can start on folder open. | Read its command in Restricted Mode. |
| 3 | ⚪ SKIPPED | `large.js` | The file exceeded the size limit. | Review it separately if setup can run it. |

This is an example report. A real report shows the scan results and the snapshot commit when available. Severity markers always appear with text.

## Quick install

### npm or pnpm

If you already have Node.js and Python 3.9 or newer, install the published release globally:

```sh
npm i -g repobeak
pnpm add -g repobeak
```

Choose one command. For the latest GitHub build, including JSON report support, use the [GitHub release install](installers/ONLINE.md).

### Automatic setup

Use the command for your system. It downloads the launcher from this project's public GitHub release. The launcher downloads and verifies the release bundle before running setup. No Git clone or manual ZIP extraction is needed. Automatic setup installs RepoBeak for your user account, so you can run it from any directory in a new terminal.

### WSL, Linux, or macOS

```shell
(p=$(mktemp) && trap 'rm -f -- "$p"' EXIT && curl -qfsSL "https://github.com/IIQball/repobeak/releases/latest/download/setup.sh" -o "$p" && sh "$p")
```

### Windows PowerShell

```powershell
& { $p = Join-Path $env:TEMP ("rrs-" + [guid]::NewGuid() + ".ps1"); try { Invoke-WebRequest -UseBasicParsing "https://github.com/IIQball/repobeak/releases/latest/download/setup.ps1" -OutFile $p -ErrorAction Stop; & $p } finally { Remove-Item -LiteralPath $p -Force -ErrorAction SilentlyContinue } }
```

For npm, pnpm, WinGet, and Chocolatey commands, see the [online installer guide](installers/ONLINE.md). A [download-and-extract option](installers/INSTALL.md) is also available.

## Scan a project

```text
repobeak https://github.com/OWNER/REPO
repobeak https://github.com/OWNER/REPO --save-to "./repo.zip"
repobeak "/path/to/project"
repobeak --help
repobeak --version
repobeak --self-test
repobeak --format json -- https://github.com/OWNER/REPO
```

For a GitHub scan, paste the public repository's main HTTPS URL. The scanner accepts an optional trailing slash or `.git` suffix. Use the main repository page when you have a link to a branch, file, or issue. The scanner downloads the default branch directly from GitHub's archive host over HTTPS, follows no redirects, and reads the ZIP without extracting or running project files. It displays the commit when the archive includes it.

The default URL scan keeps the archive only for the duration of the scan and removes it when finished. Add `--save-to "./repo.zip"` to keep the exact ZIP you scanned. Choose a new filename in an existing directory. The saved file is a source snapshot without Git history and stays on disk until you remove it yourself.

GitHub URL scans are limited to a 32 MiB download, 20,000 entries, and 64 MiB of eligible file content. Private repositories, other hosts, and downloads through a network proxy are outside this mode. Source archives can omit files, such as submodule contents. Use a local folder when you need to scan a specific checkout.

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
