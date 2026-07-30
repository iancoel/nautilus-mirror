import logging

import pytest
from nautilus_astrochem.inputs import FeaturesFlags, Parameters
from pydantic import ValidationError


def test_structure_type_args():
    with pytest.raises(ValidationError):
        _ = Parameters(features_flags=FeaturesFlags(structure_type='1D_no_diff', is_structure_evolution=True))


def test_structure_type_setter():
    p = Parameters(features_flags=FeaturesFlags(is_structure_evolution=True))

    with pytest.raises(ValidationError):
        p.features_flags.structure_type = '1D_no_diff'


def test_structure_evolution_dust_1d():
    with pytest.raises(ValidationError):
        _ = Parameters(features_flags=FeaturesFlags(is_dust_1D=True, is_structure_evolution=True))


def test_is_grain_reactions_h2_adhoc_form(caplog):
    with caplog.at_level(logging.WARNING):
        Parameters(features_flags=FeaturesFlags(is_grain_reactions=False, is_h2_adhoc_form=False))

    assert (
        '`is_grain_reactions=False` is not compatible with `is_h2_adhoc_form=False`, the code will behave as `is_h2_adhoc_form=True`'
        in caplog.text
    )
