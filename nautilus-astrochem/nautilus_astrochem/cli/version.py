from dataclasses import dataclass

from loguru import logger


@dataclass
class Version:
    """Print the version of the package."""

    def run(self):  # noqa: PLR6301
        import importlib.metadata

        version = importlib.metadata.version('nautilus-astrochem')

        logger.info(f'nautilus-astrochem: {version}')
