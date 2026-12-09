"""Build the shareable installer bundle from the checked-out scanner source."""

import argparse
import ast
import hashlib
import json
import os
import shutil
import subprocess
import tempfile
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("destination", type=Path)
    output = parser.parse_args().destination.resolve()
    output.mkdir(parents=True, exist_ok=True)
    scripts = Path(__file__).resolve().parent
    source = scripts.parent / "repo_risk_scan.py"
    version = json.loads((scripts / "package.json").read_text(encoding="utf-8"))[
        "version"
    ]
    source_version = next(
        ast.literal_eval(statement.value)
        for statement in ast.parse(source.read_bytes()).body
        if isinstance(statement, ast.Assign)
        and any(
            isinstance(target, ast.Name) and target.id == "__version__"
            for target in statement.targets
        )
    )
    if source_version != version:
        parser.error("the scanner and npm versions must match")
    license_file = source.with_name("LICENSE")
    npm = shutil.which("npm.cmd" if os.name == "nt" else "npm")
    if npm is None:
        parser.error("npm is required to build the installer bundle")

    with tempfile.TemporaryDirectory() as folder:
        stage = Path(folder)
        for name in ("launcher.cjs", "package.json"):
            shutil.copyfile(scripts / name, stage / name)
        shutil.copyfile(license_file, stage / "LICENSE")
        app = stage / "repo-risk-scanner.pyz"
        with ZipFile(app, "w") as archive:
            archive.writestr(
                ZipInfo("__main__.py"), source.read_bytes(), compress_type=ZIP_DEFLATED
            )
            archive.write(license_file, "LICENSE")
        packed = subprocess.run(
            [
                npm,
                "pack",
                "--ignore-scripts",
                "--cache",
                str(stage / ".npm-cache"),
                "--json",
            ],
            cwd=stage,
            text=True,
            capture_output=True,
            check=False,
        )
        if packed.returncode:
            raise SystemExit(packed.stderr or f"npm pack failed ({packed.returncode}).")
        package = stage / json.loads(packed.stdout)[0]["filename"]
        bundle = output / f"repo-risk-scanner-installers-v{version}.zip"
        with ZipFile(bundle, "w", compression=ZIP_DEFLATED) as archive:
            for name in ("install.sh", "install.ps1", "INSTALL.md"):
                archive.write(scripts / name, name)
            archive.write(license_file, "LICENSE")
            archive.write(app, app.name)
            archive.write(package, "repo-risk-scanner.tgz")
    digest = hashlib.sha256(bundle.read_bytes()).hexdigest()
    for name in ("setup.sh", "setup.ps1"):
        template = (scripts / f"{name}.in").read_text(encoding="utf-8")
        script = template.replace("@VERSION@", version).replace("@SHA256@", digest)
        (output / name).write_text(script, encoding="utf-8", newline="\n")
    print(f"{digest}  {bundle.name}")


if __name__ == "__main__":
    main()
