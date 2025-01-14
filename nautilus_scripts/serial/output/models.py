from pydantic import BaseModel

from .._utils.group import GroupModels


class Output(BaseModel, GroupModels):
    pass
