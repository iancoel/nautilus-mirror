import glob
import shutil
from pathlib import Path


def guard():
    """Ensure that the current directory is safe to be processed."""
    guard_file = 'parameters.in'
    if Path(guard_file).exists():
        return

    raise FileNotFoundError(f'`{guard_file}` not found. Maybe not a nautilus directory, better be safe.')


def main():
    """Script to clean files from a nautilus simulation."""
    # Check if the current directory is a nautilus directory.
    guard()

    file_patterns = ['*.out',
                '*.tmp',
                '*.percentage',
                '*.reaction',
                '*.pdf',
                '*.sh.*']
    directories = ['ab', 'struct']

    for pattern in file_patterns:
        for file in glob.glob(pattern, recursive=False):
            Path(file).unlink()

    for dir in directories:
        dir = Path(dir)
        if dir.is_dir():
            shutil.rmtree(dir)




if __name__ == '__main__':
    main()
