module config
   use numerical_types
   implicit none(type, external)

   public

   type reactions
      integer :: nb_reactions !< total number of reactions
      integer :: nb_species !< total number of species. Species are ordered. First, there are the nb_gaseous_species ones, and after, the nb_surface_species ones.
      integer :: nb_gaseous_species !< number of species that are gaseous
      integer :: nb_surface_species !< number of species that are on the surface of grains
      integer :: NB_PRIME_ELEMENTS !< Number of prime element that compose molecules, such as H, He, C and so on.
      integer :: nb_species_for_grain !< number of species involved in grain surface reactions (can be gas or grain phase elements)
      integer :: nb_surface_reactions !< number of reactions on the grain surface
      integer :: nb_species_for_gas !< number of species involved in gas phase reactions (can be gas or grain phase elements)
      integer :: nb_gas_phase_reactions !< number of reactions in gas phase
   end type reactions

end module config
