from typing import Final

from fortranformat import FortranRecordReader

from .hardcoded_values import MAX_COMPOUNDS, MAX_PRODUCTS, MAX_REACTANTS, NB_PRIME_ELEMENTS


reaction_format: Final[FortranRecordReader] = FortranRecordReader(
    f'({MAX_REACTANTS}A11,1x,{MAX_PRODUCTS}A11,3D11.3,23x,I3,2i7,i3,i6)')
reaction_format_full: Final[FortranRecordReader] = FortranRecordReader(
    f'({MAX_REACTANTS}A11,1x,{MAX_PRODUCTS}A11,3D11.3,23x,I3,2i7,i3,i6,i3,i3)')

element_format: Final[FortranRecordReader] = FortranRecordReader('(a11, f8.3)')
species_format: Final[FortranRecordReader] = FortranRecordReader(
    f'(A11,i3,{NB_PRIME_ELEMENTS}(I3))')

structure_evolution_format: Final[FortranRecordReader] = FortranRecordReader(
    '4D10.3')

static1D_format: Final[FortranRecordReader] = FortranRecordReader('9D13.6')

abundances_format: Final[FortranRecordReader] = FortranRecordReader(
    '(A11,3x,D13.6)')

surface_parameters_format: Final[FortranRecordReader] = FortranRecordReader(
    '(A11,I4,F9.0,F6.0,29X,F8.2)')

activation_energies_refs_format: Final[FortranRecordReader] = FortranRecordReader(
    '(A11)')


