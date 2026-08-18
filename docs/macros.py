from __future__ import annotations  # ruff: ignore[implicit-namespace-package]

from typing import TYPE_CHECKING

if TYPE_CHECKING:
    from zensical.extensions.macros import MacroEnv


def define_env(env: MacroEnv):
    # Dirty patch to support project.markdown_extensions.pymdownx.blocks.admonition from output of markdown-exec
    try:
        from markdown_exec import markdown_config
    except ImportError:
        return

    extensions = env.conf.get('markdown_extensions')
    mdx_configs = env.conf.get('mdx_configs')

    if extensions is not None:
        markdown_config.save(extensions, mdx_configs or {})

    @env.macro
    def icon_in2p3() -> str:  # pyright: ignore[reportUnusedFunction]
        """Return logo for in2p3 forge"""
        return '![](https://img.shields.io/badge/IN2P3-green.svg?style=for-the-badge&logo=gitlab&logoColor=white)'

    @env.macro
    def icon_framagit() -> str:  # pyright: ignore[reportUnusedFunction]
        """Return logo for Framagit forge"""
        return '![](https://img.shields.io/badge/Framagit-grey.svg?style=for-the-badge&logo=gitlab&logoColor=white)'
