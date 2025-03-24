import argparse
import difflib
import functools
from pathlib import Path
from typing import List, Optional, Tuple


def list_files(dir: Path) -> list[Path]:
    """List all files recursively in a directory relative to the passed directory."""
    return [e.relative_to(dir) for e in dir.rglob('*')]


def compare_file(file1: Path, file2: Path, binary: bool = False) -> str | None:
    """Generate the diff between two files.

    Args:
        file1: Reference file
        file2: File to be checked
        binary: Open files in binary mode. Defaults to False.

    Returns:
        The generated diff
    """
    if not file1.is_file():
        return f'--- {file1.as_posix()}\n+++ ``\n@@ -? +? @@\n'

    if not file2.is_file():
        return f'--- ``\n+++ {file2.as_posix()}\n@@ -? +? @@\n'

    mode = 'rb' if binary else 'r'

    files_arg = [file1.as_posix(), file2.as_posix()]

    lineterm = ' '

    diff = difflib.unified_diff

    if binary is True:
        diff = functools.partial(difflib.diff_bytes, diff)

        files_arg = [arg.encode() for arg in files_arg]
        lineterm = lineterm.encode()

    with open(file1, mode) as f1, open(file2, mode) as f2:
        diff_out = diff(f1.readlines(),
                        f2.readlines(), *files_arg,
                        n=0, lineterm=lineterm)

    list_diff = [line for line in diff_out]

    return None if list_diff == [] else '\n'.join(list_diff)


def compare_execution(exec1_dir: Path, exec2_dir: Path) -> tuple[int, list[str]]:
    """Compare two directory

    Args:
        exec1_dir: Reference dir
        exec2_dir: Dir to check

    Returns:
        int: 0 if no modification, -1 if not
        list[str]: List of diff (a string for each file with modification)
    """
    files = list_files(exec1_dir)
    files2 = list_files(exec2_dir)

    files.extend(x for x in files2 if x not in files)

    exit_state: bool = True
    list_diffs: list[str] = []

    for file in files:
        diffs = compare_file(exec1_dir / file, exec2_dir /
                             file, binary=file.suffix == '.out')

        exit_state = exit_state and (diffs is None)
        if diffs is not None:
            list_diffs.append(diffs)

    return 0 if exit_state is True else -1, list_diffs


def main():
    parser = argparse.ArgumentParser()

    parser.add_argument('--ref', type=Path, required=True,
                        help='Reference data.')

    parser.add_argument('--input', type=Path,
                        required=True, help='Data to check.')

    args = parser.parse_args()

    exit_code, list_diffs = compare_execution(
        exec1_dir=args.ref, exec2_dir=args.input)
    for diff in list_diffs:
        print(diff)
    exit(exit_code)


if __name__ == '__main__':
    main()
