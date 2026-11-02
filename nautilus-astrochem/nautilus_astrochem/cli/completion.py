from __future__ import annotations

from pathlib import Path
from typing import TYPE_CHECKING, Literal

from loguru import logger

if TYPE_CHECKING:
    from collections.abc import Callable

    from tyro.extras import SubcommandApp

PROG = 'nautilus-astrochem'
"""Name of the executable"""

DEFAULT_PATHS: dict[str, Path] = {
    'fish': Path('~/.config/fish/completions') / f'{PROG}.fish',
    'bash': Path('~/.local/share/bash-completion/completions') / PROG,
    'zsh': Path('~/.zfunc') / f'_{PROG}',
}
"""Default paths for shell completion scripts"""


def app_completion(app: SubcommandApp) -> Callable[..., None]:
    """Build the `completion` subcommand bound to the given app."""

    def completion(
        shell: Literal['fish', 'bash', 'zsh', 'tcsh'],
        path: Path | Literal['-'] | None = None,
        /,
    ) -> None:
        """Write shell completion script.

        Args:
            shell: Target shell.
            path: Output file. If `None`, defaults to the usual per-user location depending of the shell.
             Use `-` to print to stdout.
        """
        target: Path | Literal['-'] = path if path is not None else DEFAULT_PATHS.get(shell, '-')
        if target != '-':
            target = target.expanduser()
            target.parent.mkdir(parents=True, exist_ok=True)

            logger.info(f'Writing completion script to `{target}`')

        # tyro handles the flag itself, writes the file, then calls sys.exit().
        app.cli(prog=PROG, args=['--tyro-write-completion', shell, str(target)])

    return completion
