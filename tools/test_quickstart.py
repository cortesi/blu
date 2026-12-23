"""Run the documented embedding example outside the blu workspace."""

import argparse
import os
from pathlib import Path
import re
import subprocess
from tempfile import TemporaryDirectory


root = Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--local", action="store_true", help="fetch from this checkout before pushing")
args = parser.parse_args()

readme = (root / "blu/README.md").read_text()
section = readme.split("## Quickstart\n", 1)[1].split("\n## ", 1)[0]
script, = re.findall(r"^```sh\n(.*?)^```$", section, re.MULTILINE | re.DOTALL)

# A later push to main must not change which commit this run checks.
revision = subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=root, text=True).strip()
script = script.replace("--branch=main", "--rev=" + revision)
env = os.environ.copy()
if args.local:
    script = script.replace("https://github.com/cortesi/blu.git", root.as_uri())
    env["BLOOD_PKG_ALLOW_LOCAL"] = "1"

with TemporaryDirectory() as directory:
    result = subprocess.run(["sh", "-eu"], input=script, cwd=directory, env=env,
                            text=True, stdout=subprocess.PIPE, check=True)
    print(result.stdout, end="")
    if result.stdout.splitlines()[-1:] != ["42"]:
        raise SystemExit("Expected the embedded script to return 42")
