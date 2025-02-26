from inspect import isclass
from typing import Type, TypeVar

from pydantic import BaseModel


T = TypeVar('T', bound=BaseModel)


def fill_model(Model: type[T], parameters: dict[str, str], mutate_parameters: bool = False) -> T:
    """Fill a model recursively, by taking arguments from a dict."""
    if mutate_parameters is False:
        parameters = parameters.copy()

    fields = {}

    for attribute, field_info in Model.model_fields.items():
        field_type = field_info.annotation

        if not isclass(field_type) or not issubclass(field_type, BaseModel):
            if attribute not in parameters:
                raise KeyError(f'Missing attribute `{attribute}`')

            fields[attribute] = parameters[attribute]
            del parameters[attribute]
            continue

        fields[attribute] = fill_model(Model=field_type,
                                       parameters=parameters,
                                       mutate_parameters=True)

    return Model(**fields)


def walk(model: BaseModel, signal_recursive: bool = False):
    """Iterate over a model recursively."""
    for k, v in model.__dict__.items():
        if k.startswith('_'):
            continue

        if isinstance(v, BaseModel):
            if signal_recursive is True:
                yield None, v.__class__.__name__
            yield from walk(v)
            continue

        yield k, v
