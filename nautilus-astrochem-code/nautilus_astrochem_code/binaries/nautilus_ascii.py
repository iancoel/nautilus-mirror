from __future__ import annotations

import sys

from .binary import NautilusAsciiBinary, invoke_binary


def nautilus_ascii_binary(binary: NautilusAsciiBinary, *, allow_sideload: bool = False):
    invoke_binary(binary, sys.argv[1:], dry=False, use_subprocess=False, allow_sideload=allow_sideload)
