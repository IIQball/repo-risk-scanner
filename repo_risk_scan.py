"""Run the shared RepoBeak scanner directly from a source checkout."""

from pathlib import Path
from runpy import run_path

if __name__ == "__main__":
    source = (
        Path(__file__).resolve().parent / "skills/repobeak/scripts/repo_risk_scan.py"
    )
    run_path(str(source), run_name="__main__")
