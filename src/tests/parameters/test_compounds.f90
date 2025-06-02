program test_compounds
   use global_variables, only: MAX_PRODUCTS, MAX_REACTANTS, MAX_COMPOUNDS
   implicit none(type, external)

   if (MAX_REACTANTS /= 3) then
      error stop
   end if

   if (MAX_PRODUCTS /= 5) then
      error stop
   end if

   if (MAX_REACTANTS + MAX_PRODUCTS /= MAX_COMPOUNDS) then
      error stop
   end if

end program test_compounds
