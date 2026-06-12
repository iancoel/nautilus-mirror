from dataclasses import dataclass


@dataclass
class Version:
    """Print the version of the package."""

    def run(self):
        import importlib.metadata

        print(f"nautilus-astrochem: {importlib.metadata.version('nautilus-astrochem')}")
