import os
from pathlib import Path

from loguru import logger


def is_editable_install(package_name: str) -> bool:
    """Allow to check if a package is installed in editable mode"""

    import importlib.metadata
    import json

    dist = importlib.metadata.distribution(package_name)
    # Editable installations have a direct_url.json with "editable": true
    direct_url = dist.read_text("direct_url.json")

    if direct_url is None:
        return False

    data = json.loads(direct_url)
    return data.get("dir_info", {}).get("editable", False)


def invoke_nautilus(cmd: list[str]) -> None:

    env = os.environ.copy()
    if is_editable_install("nautilus-astrochem-code"):
        build_dir = env.get("NAUTILUS_BUILD_DIR")
        if build_dir is None:
            raise ValueError(
                "`nautilus-astrochem-code` is installed in editable mode but `NAUTILUS_BUILD_DIR` is not set."
            )

        if not (build_dir := Path(build_dir)).exists():
            raise ValueError(
                f"Build directory `{build_dir}` does not exist."
                f"Please call meson prior to `nautilus-astrochem run`."
            )

        if not (build_dir / "src" / cmd[0]).exists():
            raise ValueError(
                f"Command `{cmd[0]}` not found in build directory `{build_dir}`."
                f"Please call meson compile prior to `nautilus-astrochem run`."
            )

        logger.warning(f"Running nautilus-astrochem in editable mode: `{build_dir}`")

        env["PATH"] = str(build_dir / "src") + os.pathsep + env.get("PATH", "")

    os.execvpe(cmd[0], cmd, env)
