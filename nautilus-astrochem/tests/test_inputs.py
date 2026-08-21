import logging
from pathlib import Path

import pytest
from nautilus_astrochem.inputs import Abundances, FeaturesFlags, OneDStatic, Parameters, StructureEvolution
from pydantic import ValidationError


class TestInputsParameters:
    filename: Path = Path('../example_simulation/parameters.in')

    @staticmethod
    def test_structure_type_args():
        with pytest.raises(ValidationError):
            _ = Parameters(features_flags=FeaturesFlags(structure_type='1D_no_diff', is_structure_evolution=True))

    @staticmethod
    def test_structure_type_setter():
        p = Parameters(features_flags=FeaturesFlags(is_structure_evolution=True))

        with pytest.raises(ValidationError):
            p.features_flags.structure_type = '1D_no_diff'

    @staticmethod
    def test_structure_evolution_dust_1d():
        with pytest.raises(ValidationError):
            _ = Parameters(features_flags=FeaturesFlags(is_dust_1D=True, is_structure_evolution=True))

    @staticmethod
    def test_is_grain_reactions_h2_adhoc_form(caplog):
        with caplog.at_level(logging.WARNING):
            Parameters(features_flags=FeaturesFlags(is_grain_reactions=False, is_h2_adhoc_form=False))

        assert (
            '`is_grain_reactions=False` is not compatible with `is_h2_adhoc_form=False`, the code will behave as `is_h2_adhoc_form=True`'
            in caplog.text
        )

    def test_file_exists(self):
        assert self.filename.exists()

    def test_load(self):
        Parameters.from_file(self.filename)


class TestInputsAbundances:
    filename: Path = Path('../example_simulation/abundances.in')

    def test_file_exists(self):
        assert self.filename.exists()

    def test_load(self):
        Abundances.from_file(self.filename)


class TestInputsStructureEvolution:
    filename: Path = Path('../example_simulation/structure_evolution.dat')

    def test_file_exists(self):
        assert self.filename.exists()

    def test_load(self):
        StructureEvolution.from_file(self.filename)


class TestInputsOneDStatic:
    filename: Path = Path('../example_simulation/1D_static.dat')

    def test_file_exists(self):
        assert self.filename.exists()

    def test_load(self):
        OneDStatic.from_file(self.filename)
