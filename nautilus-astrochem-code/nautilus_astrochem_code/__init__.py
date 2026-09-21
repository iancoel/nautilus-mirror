"""
Provides access to the `nautilus_code` and `nautilus_rates` command.
Also expose their input class.

User should use the `.call()` methods.

User should not need to import anything from this module or its submodules.
"""

from .binaries.nautilus_code import NautilusCode, nautilus_code
from .binaries.nautilus_rates import NautilusRates, nautilus_rates

__all__ = ('NautilusCode', 'NautilusRates', 'nautilus_code', 'nautilus_rates')
