from pydantic import BaseModel

from .._utils.group import GroupModels
from .abundances import Abundances
from .network import Network
from .parameters import Parameter
from .static_1D import Static1D
from .structure_evolution import StructureEvolution
from .surface_parameters import SurfaceParameters


class Input(BaseModel, GroupModels):
    parameter: Parameter
    network: Network

    abundances: Abundances

    static_1D: Static1D
    structure_evolution: StructureEvolution
    surface_parameters: SurfaceParameters
