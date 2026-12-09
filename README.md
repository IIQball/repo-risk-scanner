# Repo Risk Scanner

Check a local project for warning signs before allowing editor tasks, installing dependencies, or running the app. The scanner reads selected files as text and makes no network requests. It needs Python 3 and uses only the standard library.

## Run a check

In Windows PowerShell, use the Windows location of the scanner and project.

```powershell
py -I "C:\path\to\repo_risk_scan.py" "C:\path\to\project"
```

In WSL or Linux, run this from the scanner's folder. The project path can point anywhere you can read.

```bash
python3 -I repo_risk_scan.py "/path/to/project"
```

| Result | What to do | Exit code |
|---|---|---|
| HIGH | Stop and inspect the flagged file before allowing the code to run. | 2 |
| REVIEW FIRST | Look at the flagged file or skipped content. An ordinary install or startup script can trigger this result. | 1 |
| NO MATCHES | The checked files matched none of these rules. Keep verifying where the project came from and what it runs. | 0 |

## Coverage

The scanner looks for VS Code tasks that can run when a folder opens, npm install and startup scripts, custom npm registries, commands that send downloaded content directly to a shell, and source files that mention environment secrets, networking, and code execution together. Those signals can appear in legitimate code. A match is a place to inspect, and zero matches leaves safety unverified.

Use a stable local copy of the project. The scan skips linked directories, special files, and files larger than 2 MiB. It excludes `node_modules`, `.git`, `.venv`, and `__pycache__`. This version focuses on JavaScript and npm projects, with limited checks for Python and shell sources. It has no dependency advisory database or runtime analysis. Binaries, remotely loaded code, and patterns outside the rules can escape detection.

## Self-test

```bash
python3 -I repo_risk_scan.py --self-test
```
