from typing import Final

from fortranformat import FortranRecordReader


elemental_abundances_format: Final[FortranRecordReader] = FortranRecordReader(
    '(a11,es10.4e2, f8.3)')
