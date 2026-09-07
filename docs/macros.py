from __future__ import annotations  # ruff: ignore[implicit-namespace-package]

from typing import TYPE_CHECKING, Literal, assert_never

if TYPE_CHECKING:
    from zensical.extensions.macros import MacroEnv


def define_env(env: MacroEnv):
    style = 'for-the-badge'

    @env.macro
    def icon_forge(*, forge: Literal['in2p3', 'framagit'], is_doc: bool = False) -> str:  # pyright: ignore[reportUnusedFunction]
        """Return logo for in2p3 forge"""
        match forge:
            case 'in2p3':
                forge_str = 'IN2P3'
                forge_color = 'green'
                doc_str = 'Public'
            case 'framagit':
                forge_str = 'Framagit'
                forge_color = 'grey'
                doc_str = 'Private'
            case _:
                assert_never(forge)

        match is_doc:
            case False:
                return f'![](https://img.shields.io/badge/{forge_str}-{forge_color}.svg?style={style}&logo=gitlab&logoColor=white)'
            case True:
                return f'![](https://img.shields.io/badge/doc-{doc_str}-{forge_color}?style={style})'
            case _:
                assert_never(is_doc)

    @env.macro
    def icon_user_doc() -> str:  # pyright: ignore[reportUnusedFunction]
        return f'![](https://img.shields.io/badge/doc-Users-green?style={style})'
