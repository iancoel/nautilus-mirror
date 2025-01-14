from pathlib import Path
from typing import Iterator, Mapping

from nautilus_scripts.hdf5 import Parameter, iterator


class Grid:
    """Describe a grid of parameters, allowing to walk on it getting an index and an associated filename."""

    def __init__(self, *parameters: Parameter, simu_dir: Path):
        self.__parameters: Mapping[str, Parameter] = {p.name: p for p in parameters}
        self.__simu_dir = simu_dir

    @property
    def simu_dir(self) -> Path:
        return self.__simu_dir

    @property
    def keys(self) -> list[str]:
        return list(self.__parameters.keys())

    @property
    def shape(self) -> tuple[int, ...]:
        return tuple(self.parameter(key=key).size for key in self.keys)

    def parameter(self, key: str) -> Parameter:
        return self.__parameters[key]

    def parameters(self) -> Iterator[Parameter]:
        for parameter in self.__parameters.values():
            yield parameter

    @property
    def filename_template(self) -> str:
        return '_'.join([f'{p.short_name}{{{key}:.3e}}'
                         for key, p in self.__parameters.items()]).strip('_') + '.h5'

    def walk(self) -> Iterator[tuple[tuple[int, ...], Path]]:

        for idx, v in iterator.enumerated_product(*[self.parameter(key).value for key in self.keys]):
            point = dict(zip(self.keys, v))
            yield idx, self.simu_dir / Path(self.filename_template.format(**point))

    def random_point(self) -> Path:
        import random

        indexes = tuple(random.randint(0, dim - 1) for dim in self.shape)

        fmt = {parameter.name: parameter.value[i] for i, parameter in zip(indexes, self.parameters())}

        return self.simu_dir / self.filename_template.format(**fmt)
