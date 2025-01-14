from typing import Annotated, TypeAlias

from pydantic import StringConstraints


Str11: TypeAlias = Annotated[
    str,
    StringConstraints(max_length=11, strip_whitespace=True)]
