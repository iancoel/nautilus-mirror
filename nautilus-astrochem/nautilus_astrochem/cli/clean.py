import shutil
from dataclasses import dataclass
from pathlib import Path


@dataclass
class Clean:
    """Clean intermediary files from a nautilus simulation.
    Only if `parameters.in` exist.
    """

    def run(self):  # noqa: PLR6301
        def guard():
            """Ensure that the current directory is safe to be processed."""
            guard_file = 'parameters.in'
            if Path(guard_file).exists():
                return

            msg = f'`{guard_file}` not found. Maybe not a nautilus directory, better be safe.'
            raise FileNotFoundError(msg)

        # Check if the current directory is a nautilus directory.
        guard()

        file_patterns = [
            '*.out',
            '*.tmp',
            '*.percentage',
            '*.reaction',
            '*.pdf',
            '*.sh.*',
        ]
        directories = ['ab', 'struct']

        for pattern in file_patterns:
            for file in Path().glob(pattern):
                Path(file).unlink()

        for d in directories:
            d_ = Path(d)
            if d_.is_dir():
                shutil.rmtree(d)
