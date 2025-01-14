from pathlib import Path
from typing import Self


class GroupModels:
    @classmethod
    def from_dir(cls, d: Path) -> Self:
        fields = {}

        # Loop over each attribute of the model.
        for attribute, field_info in cls.model_fields.items():
            field_type = field_info.annotation  # Type of the attribute

            fields[attribute] = field_type.from_dir(d)

        return cls(**fields)
