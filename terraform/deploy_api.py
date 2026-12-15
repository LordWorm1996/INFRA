import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

api = Path(os.environ["APP_PATH"]) / "API"
function = os.environ["FUNCTION_NAME"]

with tempfile.TemporaryDirectory() as tmp:
    package = Path(tmp) / "package"
    subprocess.run(
        [sys.executable, "-m", "pip", "install", "--quiet", "--target", str(package),
         "--platform", "manylinux2014_x86_64", "--python-version", "3.12",
         "--only-binary=:all:", "-r", str(api / "requirements.txt")],
        check=True)
    shutil.copy(api / "app.py", package / "app.py")
    archive = shutil.make_archive(str(Path(tmp) / "api"), "zip", package)
    subprocess.run(["aws", "lambda", "update-function-code", "--function-name", function,
                    "--zip-file", "fileb://" + archive], check=True, stdout=subprocess.DEVNULL)
    subprocess.run(["aws", "lambda", "wait", "function-updated", "--function-name", function], check=True)
