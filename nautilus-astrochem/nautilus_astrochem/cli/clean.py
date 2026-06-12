import glob
import shutil
from dataclasses import dataclass
from pathlib import Path


@dataclass
class Clean:
    """Clean intermediary files from a nautilus simulation.
    Only if `parameters.in` exist.
    """

    def run(self):
        def guard():
            """Ensure that the current directory is safe to be processed."""
            guard_file = "parameters.in"
            if Path(guard_file).exists():
                return

            raise FileNotFoundError(
                f"`{guard_file}` not found. Maybe not a nautilus directory, better be safe."
            )

        # Check if the current directory is a nautilus directory.
        guard()

        file_patterns = [
            "*.out",
            "*.tmp",
            "*.percentage",
            "*.reaction",
            "*.pdf",
            "*.sh.*",
        ]
        directories = ["ab", "struct"]

        for pattern in file_patterns:
            for file in glob.glob(pattern, recursive=False):
                Path(file).unlink()

        for d in directories:
            d = Path(d)
            if d.is_dir():
                shutil.rmtree(d)
