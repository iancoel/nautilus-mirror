!******************************************************************************
! MODULE: nautilus_main
!******************************************************************************
!
! DESCRIPTION:
!> @brief Module that contains all the main routines of nautilus. Useful to
!! use them in several programs such as nautilus and unitary_tests for instance. \n\n
!!
!
!******************************************************************************

module nautilus_main
   use, intrinsic :: iso_fortran_env

   use dust_temperature_module
   use global_variables
   use input_output
   use nautilus_io, only: write_elemental_abundances, write_species
   use ode_solver
   use structure

   implicit none(type, external)

   public
contains

   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   !> @author
   !> Franck Hersant
   !
   !> @date 2003
   !
   ! DESCRIPTION:
   !> @brief Check if elementary abundances are conserved. If not, display a warning.
   !! The option CONSERVATION_TYPE can override abundances and skip the warning display.
   !
   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   subroutine check_conservation(temp_abundances)
      use global_variables

      ! Inputs/outputs
      real(double_precision), intent(inout), dimension(nb_species) :: temp_abundances !< [in,out] The list of abundances for all species.
      !! Can be overwritten if CONSERVATION_TYPE is on, and force conservation.

      ! Locals
      real(double_precision), dimension(NB_PRIME_ELEMENTS) :: elemental_abundance
      real(double_precision) :: CHASUM

      integer :: i, k

      ! --- Conserve electrons
      CHASUM = 0.0d0
      do I = 1, nb_species
         if (I /= INDEL) CHASUM = CHASUM + SPECIES_CHARGE(I)*temp_abundances(I)
      end do
      if (CHASUM <= 0.0d0) CHASUM = MINIMUM_INITIAL_ABUNDANCE
      temp_abundances(INDEL) = CHASUM

      ! --- Conserve other elements if selected
      if (CONSERVATION_TYPE > 0) then
         do K = 1, CONSERVATION_TYPE
            elemental_abundance(K) = 0.0d0
         end do
         do I = 1, nb_species
            do K = 1, CONSERVATION_TYPE
               if (I /= PRIME_ELEMENT_IDX(K)) then
                  elemental_abundance(K) = elemental_abundance(K) + species_composition(K, I)*temp_abundances(I)
               end if
            end do
         end do
         do K = 1, CONSERVATION_TYPE
            temp_abundances(PRIME_ELEMENT_IDX(K)) = INITIAL_ELEMENTAL_ABUNDANCE(K) - elemental_abundance(K)
            if (temp_abundances(PRIME_ELEMENT_IDX(K)) <= 0.0d0) temp_abundances(PRIME_ELEMENT_IDX(K)) = MINIMUM_INITIAL_ABUNDANCE
         end do
      end if

      ! Check for conservation
      call get_elemental_abundance(all_abundances=temp_abundances, el_abundances=elemental_abundance)

      call write_elemental_abundances(filename='elemental_abundances.tmp', el_abundances=elemental_abundance)

      ! VW fev 2012 add a test for the helium and H2 abundance in the gas phase
      ! warn for excessive depletion

      do k = 1, NB_PRIME_ELEMENTS
         if (abs(INITIAL_ELEMENTAL_ABUNDANCE(K) - elemental_abundance(K))/INITIAL_ELEMENTAL_ABUNDANCE(K) >= 0.01d0) then
            write (Error_unit, *) 'Caution: Element ', trim(species_name(PRIME_ELEMENT_IDX(K))), ' is not conserved'
            write (Error_unit, *) 'Relative difference: ', abs(INITIAL_ELEMENTAL_ABUNDANCE(K) - elemental_abundance(K))/ &
               INITIAL_ELEMENTAL_ABUNDANCE(K)
         end if
         if (species_name(PRIME_ELEMENT_IDX(K)) == YH) then
            if (abs(INITIAL_ELEMENTAL_ABUNDANCE(K) - (temp_abundances(INDH2)*2.0D0 + temp_abundances(INDH))/ &
                    INITIAL_ELEMENTAL_ABUNDANCE(K)) >= 0.01d0) then
               write (Error_unit, '(a,a,a,es10.2e2,a,a,a,a,a,es10.2e2)') 'H is too depleted on the grains: initial &
                  &        Y(', trim(species_name(K)), ') =', INITIAL_ELEMENTAL_ABUNDANCE(K), ' ; Y(', &
                  &       trim(species_name(INDH2)), ')*2 + Y(', trim(species_name(INDH)), ') =', &
                  &          temp_abundances(INDH2)*2.0d0 + temp_abundances(INDH)
            end if
         end if
         if (species_name(PRIME_ELEMENT_IDX(K)) == YHE) then
            if (abs(INITIAL_ELEMENTAL_ABUNDANCE(K) - temp_abundances(INDHE))/INITIAL_ELEMENTAL_ABUNDANCE(K) >= 0.01d0) then
               write (Error_unit, '(2(a,a,a,es10.2e2))') 'He is too depleted on the grains: initial Y(', &
                  trim(species_name(K)), ') =', &
                  INITIAL_ELEMENTAL_ABUNDANCE(K), &
                  ' ; Y(', trim(species_name(INDHE)), ')*2 =', &
                  temp_abundances(INDHE)
            end if
         end if
      end do

      return
   end subroutine check_conservation

   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   !> @author
   !> Christophe Cossou
   !
   !> @date 2014
   !
   ! DESCRIPTION:
   !> @brief Routine that calculate the elemantal abundances from
   !! all abundances of all species
   !
   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   subroutine get_elemental_abundance(all_abundances, el_abundances)

      ! Inputs
      real(double_precision), intent(in), dimension(nb_species) :: all_abundances !< [in] List of abundances for all existing species

      ! Outputs
      real(double_precision), intent(out), dimension(NB_PRIME_ELEMENTS) :: el_abundances !< [out] list of abundances for all fundamental elements

      ! Locals
      integer :: i, j

      el_abundances(1:NB_PRIME_ELEMENTS) = 0.0d0

      do i = 1, nb_species
         do j = 1, NB_PRIME_ELEMENTS
            el_abundances(j) = el_abundances(j) + species_composition(j, i)*all_abundances(i)
         end do
      end do

   end subroutine get_elemental_abundance

   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   ! DESCRIPTION:
   !> @brief Routine that calculate the elemantal abundances from
   !! all abundances of all species spatially
   !
   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   subroutine compute_elemental_abundances()
      use global_variables, only: abundances, elemental_abundance_s, species_composition, nb_species, NB_PRIME_ELEMENTS
      ! Locals
      integer :: i, j

      elemental_abundance_s = 0.0d0

      do i = 1, nb_species
         do j = 1, NB_PRIME_ELEMENTS
            elemental_abundance_s(j, :) = elemental_abundance_s(j, :) + species_composition(j, i)*abundances(i, :)
         end do
      end do

   end subroutine compute_elemental_abundances

   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   !> @author
   !> Christophe Cossou
   !
   !> @date 2014
   !
   ! DESCRIPTION:
   !> @brief To check coherence of the parameter files, reactions and so on.
   !! Writing information in 'info.out', appending to the file created by 'write_general_infos'
   ! There is a switch in the parameters.in file
   ! The following tests are done :
   !   - check that all species are both produced and destroyed
   !   - Check the balance of the reactions for elements and charges
   !   - check for reactions with alpha = 0
   !   - Check that Tmin < Tmax for all reactions
   !   - check for reactions with the same ID (must have the same reactants and products and
   !       have complementary T range)
   !   - check that each gas species as a grain equivalent
   !   - check that each gas neutral has a depletion reaction
   !   - check that each grain species has a desorption reaction for each type
   !   - check that each surface species has a binding energy
   !
   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   subroutine preliminary_tests()

      ! Parameters
      character(len=80), parameter :: information_file = 'info.out' !< File in which all warnings will be displayed

      ! Locals
      integer :: i, j, species, reaction, compound, element !< For loops

      ! To check production and destruction reactions for each species
      integer :: nb_production_reactions !< Number of reactions that produce a given species.
      integer :: nb_destruction_reactions !< Number of reactions that destruct a given species.
      integer :: production_reaction_id !< last reaction id for production of a given species
      integer :: destruction_reaction_id !< last reaction id for destruction of a given species
      character(len=11) :: tmp_name !< Name of one species. Only a local temporary variable used to construct the reaction string line
      character(len=80) :: reaction_line !< will store the line of a given reaction, that will be constructed by concatenation

      ! To check if reactions are equilibrated
      integer :: left_sum, right_sum !< The sum of one prime element for each side of a reaction

      ! To check reactions with identical ID's
      integer :: reaction2 !< Index for the reaction second loop
      integer :: ref_id !< reference ID to find twin reactions
      real(double_precision) :: range1_max, range2_min !< To test overlap between temperature ranges of reactions

      ! To check reactions with alpha = 0
      logical :: alpha_equal_zero !< If any (at least one) reaction has alpha = 0, then display a warning.

      ! To check gas and grain species
      logical :: no_grain_equivalent !< true if a gas species has no grain equivalent.

      ! To check that some species are at least reactant of one reaction of a given type
      logical :: no_itype !< False if one species is the reactant of at least one reaction of a given type

      ! To check reaction_ID index start and stop
      integer :: id_start, id_stop

      !-------------------------------------------------

      if (IS_TEST == 1) then
         open (12, file=information_file, position='append')

         write (12, '(a)') '!----------------------------'
         write (12, '(a)') '!     Preliminary tests      |'
         write (12, '(a)') '!----------------------------'
         close (12)

         ! Test if all species whose index is 'grain' type, are effectively "on-grain" species
         do i = nb_gaseous_species + 1, nb_species
            if ((species_name(i) (:1) /= 'J          ') .and. (species_name(i) (:1) /= 'K          ')) then
               write (Error_unit, *) 'Error: Species number ', i, ' (', trim(species_name(i)), &
                  ' is expected to be a grain species but is not'
               call exit(13)
            end if
         end do

         ! Check if all species have production AND destruction reactions
         ! Display a warning if there is only one production or destruction reactions
         open (12, file=information_file, position='append')

         write (12, *) ' ### CHECK ### if all species have production AND destruction reactions'
         do species = 1, nb_species

            ! We do not check when the species is a mantle species and the 3-phase is not activated
            if ((is_3_phase == 0) .and. (species_name(species) (1:1) == "K")) cycle

            ! This way of doing things is not the fastest, but it is the only convenient way to calculate the number of
            ! reactions involving one species without counting twice the same reaction when for instance, we have H + H -> H2

            nb_production_reactions = 0
            nb_destruction_reactions = 0

            do reaction = 1, nb_reactions
               if (any(REACTION_COMPOUNDS_ID(1:MAX_REACTANTS, reaction) == species)) then
                  nb_destruction_reactions = nb_destruction_reactions + 1
                  destruction_reaction_id = reaction
               end if

               if (any(REACTION_COMPOUNDS_ID(MAX_REACTANTS + 1:MAX_COMPOUNDS, reaction) == species)) then
                  nb_production_reactions = nb_production_reactions + 1
                  production_reaction_id = reaction
               end if
            end do

            if (nb_destruction_reactions == 0) then
               write (Error_unit, *) 'Error: ', trim(species_name(species)), ' have no destruction reaction.'
               call exit(14)
            else if (nb_destruction_reactions == 1) then
               write (12, '(a,a,a,i0,a)') 'Warning: ', trim(species_name(species)), ' have only one destruction reaction (number ', &
                  &REACTION_ID(destruction_reaction_id), '):'

               ! We construct the reaction string display
               reaction_line = trim(REACTION_COMPOUNDS_NAMES(1, destruction_reaction_id))
               do compound = 2, MAX_REACTANTS
                  tmp_name = REACTION_COMPOUNDS_NAMES(compound, destruction_reaction_id)
                  if (tmp_name /= '') then
                     reaction_line = trim(reaction_line)//" + "//trim(tmp_name)
                  end if
               end do
               reaction_line = trim(reaction_line)// &
                               " -> "// &
                               trim(REACTION_COMPOUNDS_NAMES(MAX_REACTANTS + 1, destruction_reaction_id))
               do compound = MAX_REACTANTS + 2, MAX_COMPOUNDS
                  tmp_name = REACTION_COMPOUNDS_NAMES(compound, destruction_reaction_id)
                  if (tmp_name /= '') then
                     reaction_line = trim(reaction_line)//" + "//trim(tmp_name)
                  end if
               end do
               write (12, *) trim(reaction_line)
            end if

            if (nb_production_reactions == 0) then
               write (Error_unit, *) 'Error: ', trim(species_name(species)), ' have no production reaction.'
               call exit(14)
            else if (nb_production_reactions == 1) then
               write (12, '(a,a,a,i0,a)') 'Warning: ', trim(species_name(species)), ' have only one production reaction (number ', &
                  &REACTION_ID(production_reaction_id), '):'

               ! We construct the reaction string display
               reaction_line = trim(REACTION_COMPOUNDS_NAMES(1, production_reaction_id))
               do compound = 2, MAX_REACTANTS
                  tmp_name = REACTION_COMPOUNDS_NAMES(compound, production_reaction_id)
                  if (tmp_name /= '') then
                     reaction_line = trim(reaction_line)//" + "//trim(tmp_name)
                  end if
               end do
               reaction_line = trim(reaction_line)// &
                               " -> "// &
                               trim(REACTION_COMPOUNDS_NAMES(MAX_REACTANTS + 1, production_reaction_id))
               do compound = MAX_REACTANTS + 2, MAX_COMPOUNDS
                  tmp_name = REACTION_COMPOUNDS_NAMES(compound, production_reaction_id)
                  if (tmp_name /= '') then
                     reaction_line = trim(reaction_line)//" + "//trim(tmp_name)
                  end if
               end do
               write (12, *) trim(reaction_line)
            end if
         end do
         close (12)

         ! CHECK that reactions are equilibrated (for prime elements)
         do reaction = 1, nb_reactions
            do element = 1, NB_PRIME_ELEMENTS
               left_sum = 0
               do compound = 1, MAX_REACTANTS
                  tmp_name = REACTION_COMPOUNDS_NAMES(compound, reaction)
                  if (tmp_name /= '') then
                     left_sum = left_sum + species_composition(element, REACTION_COMPOUNDS_ID(compound, reaction))
                  end if
               end do

               right_sum = 0
               do compound = MAX_REACTANTS + 1, MAX_COMPOUNDS
                  tmp_name = REACTION_COMPOUNDS_NAMES(compound, reaction)
                  if (tmp_name /= '') then
                     right_sum = right_sum + species_composition(element, REACTION_COMPOUNDS_ID(compound, reaction))
                  end if
               end do

               if (left_sum /= right_sum) then
                  write (Error_Unit, '(a,i0,a,a)') 'Error: The reaction ', REACTION_ID(reaction), ' is not equilibrated in ', &
                     trim(element_name(element))
                  call exit(15)
               end if
            end do
         end do

         ! CHECK that reactions are equilibrated (for charge)
         do reaction = 1, nb_reactions
            left_sum = 0
            do compound = 1, MAX_REACTANTS
               tmp_name = REACTION_COMPOUNDS_NAMES(compound, reaction)
               if (tmp_name /= '') then
                  left_sum = left_sum + SPECIES_CHARGE(REACTION_COMPOUNDS_ID(compound, reaction))
               end if
            end do

            right_sum = 0
            do compound = MAX_REACTANTS + 1, MAX_COMPOUNDS
               tmp_name = REACTION_COMPOUNDS_NAMES(compound, reaction)
               if (tmp_name /= '') then
                  right_sum = right_sum + SPECIES_CHARGE(REACTION_COMPOUNDS_ID(compound, reaction))
               end if
            end do

            if (left_sum /= right_sum) then
               write (Error_Unit, '(a,i0,a,a)') 'Error: The reaction ', REACTION_ID(reaction), &
                  ' is not equilibrated in electric charge.'
               call exit(15)
            end if
         end do

         ! Check reactions with alpha equal 0
         open (12, file=information_file, position='append')
         alpha_equal_zero = .false.
         write (12, *) ' ### CHECK ### reactions with alpha = 0'
         do reaction = 1, nb_reactions
            if (RATE_A(reaction) == 0.0d0) then
               alpha_equal_zero = .true.
               write (12, '(a,i0,a,a)') 'Warning: The reaction ', REACTION_ID(reaction), ' has an alpha = 0'
            end if
         end do
         close (12)

         if (alpha_equal_zero) then
            write (Error_Unit, '(a,i0,a,2(es10.3e2,a))') 'Error: Some reactions have alpha = 0. Please change alpha or comment the '
            write (Error_Unit, '(a,i0,a,2(es10.3e2,a))') 'reaction with "!" because this can cause errors in '
            write (Error_Unit, '(a,i0,a,2(es10.3e2,a))') 'branching ratio. Refers to "info.out" for the list of reactions.'
            call exit(16)
         end if

         ! Check if tmin < tmax for all reactions (else, trange is not correctly defined)
         do reaction = 1, nb_reactions
            if (REACTION_TMIN(reaction) > REACTION_TMAX(reaction)) then
               write (Error_Unit, '(a,i0,a,2(es10.3e2,a))') 'Error: The reaction ', REACTION_ID(reaction), ' has Tmin(', &
                  REACTION_TMIN(reaction), ') > Tmax(', REACTION_TMAX(reaction), ')'
               call exit(15)
            end if
         end do

         ! Check reactions with the same reaction ID. We want them to have the same reactants and products. We also want them to have
         !! complementary temperature ranges
         do reaction = 1, nb_reactions - 1
            ref_id = REACTION_ID(reaction)

            ! For each reaction, we check any other reaction (above it) that have the same ID
            ! If so, we compare compounds that MUST be equal

            do reaction2 = reaction + 1, nb_reactions
               if (REACTION_ID(reaction2) == ref_id) then
                  ! Check that they have the same reactants and products.
                  if (any(REACTION_COMPOUNDS_ID(1:MAX_COMPOUNDS, reaction) /= &
                          REACTION_COMPOUNDS_ID(1:MAX_COMPOUNDS, reaction2))) then
                     write (Error_Unit, '(a,i0,a)') &
                        'Error: The reaction with ID=', REACTION_ID(reaction), 'have the same number but not the same species.'
                     call exit(17)
                  end if

                  ! Check that temperature ranges do not overlap
                  if (REACTION_TMIN(reaction) > REACTION_TMIN(reaction2)) then
                     ! We ensure that range1 is inferior to range2
                     range1_max = REACTION_TMAX(reaction2)
                     range2_min = REACTION_TMIN(reaction)
                  else
                     range1_max = REACTION_TMAX(reaction)
                     range2_min = REACTION_TMIN(reaction2)
                  end if

                  if (range2_min < range1_max) then
                     write (Error_Unit, '(a,i0,a)') 'Error: The reactions with ID=', REACTION_ID(reaction), &
                        ' have overlapping temperature ranges'
                     write (Error_Unit, '(a,4(es10.3e2,a))') 'range1 = [', REACTION_TMIN(reaction), ';', REACTION_TMAX(reaction), &
                        &   '] ; range2 = [', REACTION_TMIN(reaction2), ':', REACTION_TMAX(reaction2), ']'
                     call exit(17)
                  end if

               end if
            end do
         end do

         ! Check gas neutral species
         do species = 1, nb_gaseous_species

            ! We are only interested in neutral species
            if (SPECIES_CHARGE(species) /= 0) then
               cycle
            end if

            ! Grain0 represent a grain, thus you can't have a grain on the surface of itself, we skip this one.
            if ((species_name(species) == YGRAIN) .or. species_name(species) == 'XH') then
               cycle
            end if

            ! Check that each gas species has a grain equivalent (J+name)
            tmp_name = 'J'//trim(species_name(species))

            no_grain_equivalent = .true.
            do i = nb_gaseous_species + 1, nb_species
               if (species_name(i) == tmp_name) then
                  no_grain_equivalent = .false.
               end if
            end do

            if (no_grain_equivalent) then
               write (Error_Unit, '(4a)') 'Warning: The species ', trim(species_name(species)), &
                  ' has no grain equivalent : ', trim(tmp_name)
               !      call exit(18)
            end if

            ! Check that each gas species has a grain equivalent (K+name)
            if (is_3_phase /= 0) then
               tmp_name = 'K'//trim(species_name(species))

               no_grain_equivalent = .true.
               do i = nb_gaseous_species + 1, nb_species
                  if (species_name(i) == tmp_name) then
                     no_grain_equivalent = .false.
                  end if
               end do

               if (no_grain_equivalent) then
                  write (Error_Unit, '(4a)') 'Warning: The species ', trim(species_name(species)), &
                     ' has no grain equivalent : ', trim(tmp_name)
                  !       call exit(18)
               end if
            end if

            ! Check that each gas neutral species has an ITYPE=99 reaction
            no_itype = .true. !<There is no itype 99 reaction while we do not find a reactant of one reaction with he correct ID
            do reaction = type_id_start(99), type_id_stop(99)
               if (any(REACTION_COMPOUNDS_ID(1:MAX_REACTANTS, reaction) == species)) then
                  no_itype = .false.
               end if
            end do

            if (no_itype) then
               write (Error_Unit, '(4a)') 'Error: The species ', trim(species_name(species)), &
                  ' has no adsorption reaction (ITYPE=99)'
               call exit(19)
            end if
         end do

         ! Check surface species
         do species = nb_gaseous_species + 1, nb_species

            ! Mantle species cannot desorb. They must be transferred to the surface before desorbing.
            if (species_name(species) (1:1) /= 'K') then

               ! Check that each surface species possess one desorption reaction (for ITYPE 15, 16, 66, 67)
               no_itype = .true. !< There is no itype 15 reaction while we do not find a reactant of one reaction with the correct ID
               do reaction = type_id_start(15), type_id_stop(15)
                  if (any(REACTION_COMPOUNDS_ID(1:MAX_REACTANTS, reaction) == species)) then
                     no_itype = .false.
                  end if
               end do

               if (no_itype) then
                  write (Error_Unit, '(4a)') 'Warning: The species ', trim(species_name(species)), &
                     ' has no desorption reaction (ITYPE=15)'
                  !      call exit(20)
               end if

               ! Check that each surface species possess one desorption reaction (for ITYPE 15, 16, 66, 67)
               no_itype = .true. !< There is no itype 16 reaction while we do not find a reactant of one reaction with the correct ID
               do reaction = type_id_start(16), type_id_stop(16)
                  if (any(REACTION_COMPOUNDS_ID(1:MAX_REACTANTS, reaction) == species)) then
                     no_itype = .false.
                  end if
               end do

               if (no_itype) then
                  write (Error_Unit, '(4a)') 'Warning: The species ', trim(species_name(species)), &
                     ' has no desorption reaction (ITYPE=16)'
                  !      call exit(20)
               end if

               ! Check that each surface species possess one desorption reaction (for ITYPE 15, 16, 66, 67)
               no_itype = .true. !< There is no itype 66 reaction while we do not find a reactant of one reaction with the correct ID
               do reaction = type_id_start(66), type_id_stop(66)
                  if (any(REACTION_COMPOUNDS_ID(1:MAX_REACTANTS, reaction) == species)) then
                     no_itype = .false.
                  end if
               end do

               if (no_itype) then
                  write (Error_Unit, '(4a)') 'Warning: The species ', trim(species_name(species)), &
                     ' has no desorption reaction (ITYPE=66)'
                  !      call exit(20)
               end if

               ! Check that each surface species possess one desorption reaction (for ITYPE 15, 16, 66, 67)
               no_itype = .true. !< There is no itype 67 reaction while we do not find a reactant of one reaction with the correct ID
               do reaction = type_id_start(67), type_id_stop(67)
                  if (any(REACTION_COMPOUNDS_ID(1:MAX_REACTANTS, reaction) == species)) then
                     no_itype = .false.
                  end if
               end do

               if (no_itype) then
                  write (Error_Unit, '(4a)') 'Warning: The species ', trim(species_name(species)), &
                     ' has no desorption reaction (ITYPE=67)'
                  !      call exit(20)
               end if

            end if

         end do

         ! Check reactions id indexes (if they overlap, or miss some indexes)
         do i = 0, MAX_NUMBER_REACTION_TYPE - 1
            if ((type_id_start(i) == 0) .and. (type_id_stop(i) == 0)) then
               cycle ! Reaction type not defined
            end if

            if ((type_id_start(i) > type_id_stop(i))) then
               write (Error_Unit, '(3(a,i0),a)') 'Error: For ITYPE=', i, ' index start > index stop (', type_id_start(i), &
                  ' > ', type_id_stop(i), ')'
               call exit(21)
            end if
         end do

         ! To reconstruct the range of indexes only by sub-ranges of each ITYPE. We must then get the total range or reactions ID
         ! We assume that type_id_start(j) < type_id_stop(j)
         id_start = -1 !< We must not initialize to 0 because 0 is expected to be the final value. Thus, to avoid problems, -1 is a safe value
         id_stop = -1
         do i = 0, MAX_NUMBER_REACTION_TYPE - 1
            if (type_id_stop(i) == 0) then
               cycle ! Reaction type not defined
            end if

            !< We must not initialize to 0 because 0 is expected to be the final value. Thus, to avoid problems, -1 is a safe value
            if (id_start == -1) then
               id_start = type_id_start(i)
            end if

            if (id_stop == -1) then
               id_stop = type_id_stop(i)
            end if

            do j = 0, MAX_NUMBER_REACTION_TYPE - 1
               if ((id_stop + 1) == type_id_start(j)) then
                  id_stop = type_id_stop(j)
               else if ((id_start - 1) == type_id_stop(j)) then
                  id_start = type_id_start(j)
               end if
            end do
         end do

         if (id_start > 1) then
            write (Error_Unit, '(a,i0,a)') 'Error: Reaction ID = ', id_start - 1, &
               " doesn't belong to any reaction type when looking"
            write (Error_Unit, '(a)') '       into type_id_start(:) and type_id_stop(:).'
            write (Error_Unit, '(a,2(i0,a))') 'Reaction range indexed : [', id_start, ';', id_stop, ']'
            write (Error_Unit, *) REACTION_COMPOUNDS_NAMES(:, id_start - 1)
            call exit(21)
         end if
         if (id_stop /= maxval(type_id_stop(0:MAX_NUMBER_REACTION_TYPE - 1))) then
            write (Error_Unit, '(a,i0,a)') 'Error: Reaction ID = ', id_stop + 1, " doesn't belong to any reaction type when looking"
            write (Error_Unit, '(a)') '       into type_id_start(:) and type_id_stop(:).'
            write (Error_Unit, '(a,2(i0,a))') 'Reaction range indexed: [', id_start, ';', id_stop, ']'
            call exit(21)
         end if

         ! Above tests are done only if IS_TEST=1.
      end if

   end subroutine preliminary_tests

   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   !> @author
   !> Christophe Cossou
   !
   !> @date 2014
   !
   ! DESCRIPTION:
   !> @brief Routine that contain all initialisation that needs to be done in the code
   !! before the integration
   !
   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   subroutine initialisation()
      use configuration, only: get_default_filenames, get_default_network_filenames, parse_command_arguments_files
      use global_variables

      ! Locals
      integer :: i, j ! For loops
      real(double_precision), dimension(:), allocatable :: temp_abundances !< Temporary variable to store abundances summed over all 1D points
      real(double_precision) :: CHASUM

      ! Initialize file names
      input_filenames = get_default_filenames()
      network_filenames = get_default_network_filenames()
      behavior_flags = get_default_behavior_flags()

      ! Override default using cli args
      call parse_command_arguments_files(input_filenames, network_filenames, behavior_flags)
      ! Patch netcdf output:
      if (allocated(input_filenames%netcdf_output) .and. input_filenames%netcdf_output /= '') then
         netcdf_filename = input_filenames%netcdf_output
         enable_netcdf_support = .true.
      end if

      ! Initializing global time
      current_time = 0.0d0

      ! Read list of prime elements, including their atomic mass (in AMU)
      call read_element_in()

      ! Get various size needed for allocatable arrays
      call get_array_sizes()

      ! Read simulation parameters. Need to read it before initializing arrays because some of the arrays sizes are carved into it.
      call read_parameters_in()

      ! Initialize structure evolution
      select case (IS_STRUCTURE_EVOLUTION)
      case (0)
         get_structure_properties => get_structure_properties_fixed

      case (1)
         call init_structure_evolution()

         get_structure_properties => get_structure_properties_table

      case default
         write (error_unit, *) 'The is_structure_evolution="', IS_STRUCTURE_EVOLUTION, '" cannot be found.'
         write (error_unit, *) 'Values possible : 0: no ; 1: yes'
         write (error_unit, '(a)') 'Error in structure: subroutine init_structure_evolution'
         call exit(9)
      end select

      ! Initialize grain temperature
      select case (GRAIN_TEMPERATURE_TYPE)
      case ('fixed') !Tgrain = initial_Tgrain
         get_grain_temperature => get_grain_temperature_fixed

      case ('table_evolv') ! Tgrain read from a table
         get_grain_temperature => get_grain_temperature_table_evolv

      case ('table_1D') ! Tgrain read from a table
         get_grain_temperature => get_grain_temperature_table_1D

      case ('gas') ! Tgrain = Tgas
         get_grain_temperature => get_grain_temperature_gas

      case ('computed') ! Tgrain computed consistently
         get_grain_temperature => get_grain_temperature_computed

      case ('computed_hocuk') ! Tgrain computed consistently
         get_grain_temperature => get_grain_temp_computed_hocuk

      case default
         write (error_unit, *) 'The GRAIN_TEMPERATURE_TYPE="', GRAIN_TEMPERATURE_TYPE, '" cannot be found.'
         write (error_unit, *) 'Values possible : fixed, table_evolv, table_1D, gas, computed'
         write (error_unit, '(a)') 'Error in subroutine initialisation.'
         call exit(10)
      end select

      ! Init global allocatable arrays. From now on, we can read data files
      call initialize_global_arrays()

      !0D, 1D_no_diff
      ! Initialize structure pointers
      select case (STRUCTURE_TYPE)
      case ('0D') ! No structure at all. Point towards routines that do almost nothing.
         get_timestep => get_timestep_0D
         structure_diffusion => structure_no_diffusion

         !  case('1D_diff') ! 1D structure with species diffusion
         !    call init_1D_static()
         !    get_timestep => get_timestep_1D_diff
         !    structure_diffusion => structure_diffusion_1D

      case ('1D_no_diff') ! 1D structure but without species diffusion
         call init_1D_static()
         get_timestep => get_timestep_0D
         structure_diffusion => structure_no_diffusion

      case default
         write (error_unit, *) 'The STRUCTURE_TYPE="', STRUCTURE_TYPE, '" cannot be found.'
         write (error_unit, *) 'Values possible : 0D, 1D_no_diff'
         write (error_unit, '(a)') 'Error in subroutine initialisation.'
         call exit(21)
      end select

      ! Read list of species, either for gas or grain reactions
      call read_species()

      ! Read list of reactions for gas and grains
      call read_reactions()

      ! Overwrite the parameter file to update the syntax, organization and add default values for parameters that did not exist or weren't defined
      !      call write_parameters()

      ! Set initial abundances. Will define a minimum value for species that are not present in the input file
      call read_abundances()

      ! From the total list of species, determine the exact number of species that are in gas phase, and on the surface of grains.
      ! This is different from the list in input files were the lists correspond to species NEEDED for reactions in gas phase or on grains.
      ! Gas species can be needed for surface reactions, and vice versa.
      call get_gas_surface_species()

      ! Initialization of elemental/chemical quantities
      call index_datas()

      ! Calculate the initial abundances for all elements that compose the species
      ! Here it is assumed that all the cells in 1D have the same elemental abundances
      allocate (temp_abundances(nb_species))
      temp_abundances(1:nb_species) = sum(abundances(1:nb_species, 1:spatial_resolution), dim=2)/float(spatial_resolution)
      call get_elemental_abundance(all_abundances=temp_abundances(1:nb_species), el_abundances=INITIAL_ELEMENTAL_ABUNDANCE)

      ! Store initial elemental abundances
      call write_elemental_abundances(filename='elemental_abundances.out', el_abundances=INITIAL_ELEMENTAL_ABUNDANCE)

      ! Recompute initial_dtg_mass_ratio to remove He
      ! In the following, initial_dtg_mass_ratio is used as a H/dust mass ratio
      do i = 1, NB_PRIME_ELEMENTS
         if (species_name(PRIME_ELEMENT_IDX(I)) == YHE) then
            initial_dtg_mass_ratio = initial_dtg_mass_ratio*(1.0d0 + 4*INITIAL_ELEMENTAL_ABUNDANCE(I))
         end if
      end do

      ! Compute the grain abundance
      GTODN = (4.0d0*PI*GRAIN_DENSITY*grain_radius*grain_radius*grain_radius)/(3.0d0*initial_dtg_mass_ratio*AMU)

      abundances(INDGRAIN, 1:spatial_resolution) = 1.0/GTODN

      if (is_dust_1D == 1) then
         do i = 1, spatial_resolution
            abundances(INDGRAIN, i) = 1/GTODN_1D(i)
            abundances(INDGRAIN_MINUS, i) = 0.0D0
         end do
      end if

      !Compute the initial abundance of electrons
      ! this is particularly needed for 1D simulations since the subroutine check_conservation is not done in 1D

      do j = 1, spatial_resolution
         CHASUM = 0.0d0
         do I = 1, nb_species
            if (I /= INDEL) CHASUM = CHASUM + SPECIES_CHARGE(I)*abundances(I, j)
         end do
         if (CHASUM <= 0.0d0) CHASUM = MINIMUM_INITIAL_ABUNDANCE
         abundances(INDEL, j) = CHASUM
      end do

      ! Set the electron abundance via conservation===========
      ! And check at the same time that nls_init has the same elemental abundance
      ! as nls_control
      ! Make comparison for the sum of abundances for a 0D structure evolving with time. Here the initial abundance of electrons was also computed

      if (spatial_resolution == 1) then
         call check_conservation(abundances(1:nb_species, 1))

         ! physical structure evolving with time
         call get_structure_properties(time=current_time, & ! Inputs
                                       Av=visual_extinction(1), density=H_number_density(1), & ! Outputs
                                       gas_temperature=gas_temperature(1), zeta=CR_IONISATION_RATE_1D(1)) ! Outputs
      end if

      call get_grain_temperature(space=1, time=current_time, gas_temperature=gas_temperature(1), Av=visual_extinction(1), &
                                 uv_factor=UV_FLUX, & ! Inputs
                                 grain_temperature=dust_temperature(1)) ! Outputs

      ! We can't add input variables in dlsodes called routines, so we must store the values as global variables
      actual_gas_temp = gas_temperature(1)
      actual_dust_temp = dust_temperature(1)
      actual_av = visual_extinction(1)
      actual_gas_density = H_number_density(1)
      actual_zeta = CR_IONISATION_RATE_1D(1)

      ! Write species name/index correspondence
      call write_species()

      ! Initialize indices of reactants and products
      call set_chemical_reactants()

      ! Initialize the arrays that list, for each species, the reactions using it as a reactant
      !! max_reactions_same_species is set here. nb_reactions_using_species and relevant_reactions array are set here.
      call init_relevant_reactions()

      ! Calculate the optimum number for temporary solving-arrays in ODEPACK, based on the number of non-zeros values in
      !! the jacobian
      call count_nonzeros()

      ! Write information about the code at the very end of initialisation
      call write_general_infos()

      ! Do preliminary tests, before starting the integration
      ! Writing information in 'info.out', appending to the file created by 'write_general_infos'
      call preliminary_tests()

   end subroutine initialisation

   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   !> @author
   !> Franck Hersant
   !
   !> @date 2003
   !
   ! DESCRIPTION:
   !> @brief Read and retrieve information for species.
   !! Save index for prime elements in the full species array
   !!
   !! Save other interesting index for special species
   !
   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   subroutine index_datas()
      use global_variables

      ! Locals
      integer :: ILAB, j, k, i, isptemp
      integer :: KSUM ! sum of number of primary element composing the species. If equal to 1, the current species is elemental

      ! Set elements' characteristics=========================================
      ! --- Find the atomic species associated with a given element

      ILAB = 1
      do J = 1, nb_species
         KSUM = 0
         ! ------ Calculate species' elemental_mass
         ! KSUM = SUM(species_composition(:, J))
         do K = 1, NB_PRIME_ELEMENTS
            KSUM = KSUM + species_composition(K, J)
         end do

         ! ------ Check for atomic species
         if ((KSUM == 1) .and. (SPECIES_CHARGE(J) == 0) .and. &
             (species_name(J) (:1) /= 'J          ') .and. (species_name(J) (:1) /= 'K          ') .and. &
             (species_name(J) (:1) /= 'X          ')) then
            if (ILAB > NB_PRIME_ELEMENTS) then
               write (Error_unit, *) '***More fundamental elements than NB_PRIME_ELEMENTS***'
               call exit(3)
            end if
            ! --------- Save species number
            PRIME_ELEMENT_IDX(ILAB) = J
            ILAB = ILAB + 1
         end if

         ! ------ Check for electron species number
         if (species_name(J) == YE) then
            INDEL = J
         end if
      end do

      if (any(PRIME_ELEMENT_IDX == 0)) then
         print *, 'Missing elemental species in gas_species.in'
         print *, 'Only found:', species_name(PRIME_ELEMENT_IDX(1:ILAB - 1))
         stop 1
      end if

      ! --- Re-arrange order of elements to match species_composition columns (reactions file)
      do J = 1, NB_PRIME_ELEMENTS - 1
         if (species_composition(J, PRIME_ELEMENT_IDX(J)) /= 1) then
            do K = J + 1, NB_PRIME_ELEMENTS
               if (species_composition(J, PRIME_ELEMENT_IDX(K)) == 1) then
                  ISPTEMP = PRIME_ELEMENT_IDX(K)

                  PRIME_ELEMENT_IDX(K) = PRIME_ELEMENT_IDX(J)

                  PRIME_ELEMENT_IDX(J) = ISPTEMP
               end if
            end do
         end if
      end do

      ! Set species' characteristics==========================================

      ! --- Set reference species
      do I = 1, nb_species
         ! ------ Calculate elemental_masses
         SPECIES_MASS(I) = sum(elemental_mass*species_composition(:, I))

         if (species_name(I) == YE) SPECIES_MASS(I) = ELECTRON_MASS ! electron mass in amu
         if (species_name(I) == YGRAIN .or. species_name(I) == 'GRAIN-') then
            SPECIES_MASS(I) = 4.0*PI*grain_radius*grain_radius*grain_radius*GRAIN_DENSITY/3.0/AMU
         end if
      end do

      ! Initialize the Av/NH ratio
      ! Can be scaled for different dust/gas ratios
      ! Here initial_dtg_elemental_mass_ratio is the original dust/gas elemental_mass ratio (from nls_control.d)
      ! initial_dtg_elemental_mass_ratio is changed later into the dust/hydrogen elemental_mass ratio

      AV_NH_ratio = 5.34d-22*(initial_dtg_mass_ratio/1.0d-2)

      ! Find ITYPE first and last reactions===================================
      do I = 0, MAX_NUMBER_REACTION_TYPE - 1
         type_id_start(I) = 0
         type_id_stop(I) = 0
         do J = 1, nb_reactions
            if ((REACTION_TYPE(J) == I) .and. (type_id_start(I) == 0)) type_id_start(I) = J
            if (REACTION_TYPE(J) == I) type_id_stop(I) = J
         end do
      end do

      ! Find the index of CO, H2, H, He and grain0
      do i = 1, nb_species
         if (species_name(i) == YH2) INDH2 = i
         if (species_name(i) == YH) INDH = i
         if (species_name(i) == YJH) INDJH = i
         if (species_name(i) == YCO) INDCO = i
         if (species_name(i) == YHE) INDHE = i
         if (species_name(i) == YN2) INDN2 = i
         if (species_name(i) == YGRAIN) INDGRAIN = i
         if (species_name(i) == 'GRAIN-') INDGRAIN_MINUS = i
      end do

      ! Compute nb_sites_per_grain = number of sites per grain
      nb_sites_per_grain = SURFACE_SITE_DENSITY*4.0d0*PI*grain_radius**2

      ! Initialise reaction rates=============================================
      call init_reaction_rates()

      return
   end subroutine index_datas

   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   !> @author
   !> Franck Hersant
   !
   !> @date 2000
   !
   ! DESCRIPTION:
   !> @brief compute surface info (thermodynamic, quantum and kinetic data)
   !! from datafiles
   !
   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   subroutine init_reaction_rates()
      use global_variables
      use utilities, only: get_linenumber

      ! Locals
      real(double_precision), dimension(nb_species) :: REA1, REA2, REA4
      real(double_precision), dimension(nb_species) :: SMASS
      real(double_precision) :: SMA, REDMAS, STICK, EVFRAC, DHFSUM, SUM1, SUM2
      integer, dimension(nb_reactions) :: INT1
      integer :: NGS, NEA, NPATH, NEVAP, ATOMS
      character(len=11), dimension(nb_species) :: GSPEC
      real(double_precision) :: EVFRAC_CD3_2prods(2, nb_reactions) !< dim(2,nb_reactions) Evaporation fraction for chemical desorption Fredon et al. formalism 2 products

      real(double_precision) :: cond
      integer :: i, j, k, l, n4, n5, n6, index_nevap, index_nevap2, index_nevap3, index_nevap4

      character(len=4096) :: filename !< name of the file to be read
      character(len=80) :: line_format
      character(len=200) :: line
      character(len=1), parameter :: comment_character = '!' !< character that will indicate that the rest of the line is a comment
      integer :: comment_position !< the index of the comment character on the line. if zero, there is none on the current string
      integer :: err !< to store the state of a read instruction

      logical :: isDefined

      ! Set accretion rate====================================================

      ! COND is used to calculate R_acc = (sigma_d) * <v_i> * n_i * n_d
      ! Uses 'Mean' Maxwellian speed, rather than RMS (is this justifiable?)

      COND = PI*grain_radius*grain_radius*sqrt(8.0d0*K_B/PI/AMU)
      EVFRAC_CD3_2prods(:, :) = 0.0d0

      ! --- Evaluate sticking coeff and accretion rate factor for each species
      STICK = 0.0d0
      do I = 1, nb_species
         if (SPECIES_CHARGE(I) == 0) then
            STICK = sticking_coeff_neutral
         else if (SPECIES_CHARGE(I) > 0) then
            STICK = sticking_coeff_positive
         else ! (SPECIES_CHARGE(I).LT.0)
            STICK = sticking_coeff_negative
         end if
         !         if (species_name(I).EQ.YH2)      STICK=0.d0
         !         if (species_name(I).EQ.YHE)      STICK=0.d0
         !         if (species_name(I).EQ.YH)       STICK=0.d0
         if (species_name(I) == YHEP) STICK = 0.0d0
         if (species_name(I) == 'e-         ') STICK = 0.0d0
         if (species_name(I) == 'H+         ') STICK = 0.0d0
         if (species_name(I) == YGRAIN) STICK = 0.0d0
         if (species_name(I) == 'GRAIN-     ') STICK = 0.0d0
         !         if (species_name(I).EQ.'H-')     STICK=0.d0
         !         if (species_name(I).EQ.'H2+')    STICK=0.d0

         if (I > nb_gaseous_species) STICK = 0.0d0
         STICK_SPEC(i) = STICK
         !ACC_RATES_PREFACTOR(I)=COND*STICK/SQRT(SPECIES_MASS(I))
      end do

      ! Read in molecular information for surface rates=======================

      ! Reading list of species for gas phase
      filename = network_filenames%surface_parameters
      inquire (file=filename, exist=isDefined)
      if (isDefined) then
         call get_linenumber(filename=filename, nb_lines=NGS)
         open (10, file=filename, status='old')
         i = 0
         do
            read (10, '(a)', iostat=err) line
            if (err /= 0) exit

            ! We get only what is on the left of an eventual comment parameter
            comment_position = index(line, comment_character)

            ! if there are comments on the current line, we get rid of them
            if (comment_position /= 0) then
               line = line(1:comment_position - 1)
            end if

            if (line /= '') then
               i = i + 1
               read (line, '(A11,I4,F9.0,F6.0,29X,F8.2)') GSPEC(I), INT1(I), REA1(I), REA2(I), REA4(I)
            end if
         end do
         close (10)
      else
         write (Error_unit, *) 'Error: The file ', trim(filename), ' does not exist.'
         call exit(1)
      end if

      ! --- Transfer from dummies to arrays with correct species numbers
      do I = 1, nb_species
         SMASS(I) = 0.0d0
         BINDING_ENERGY(I) = 0.0d0
         DIFFUSION_BARRIER(I) = 0.0d0
         FORMATION_ENTHALPY(I) = 0.0d0
         do J = 1, NGS
            if (species_name(I) == GSPEC(J)) then
               SMASS(I) = dble(INT1(J))
               BINDING_ENERGY(I) = REA1(J)
               DIFFUSION_BARRIER(I) = REA2(J)
               FORMATION_ENTHALPY(I) = REA4(J)

               ! If the Eb(K) is null, then we estimate
               if (DIFFUSION_BARRIER(I) == 0.0d0) then
                  if (species_name(i) (1:1) == "J") then
                     DIFFUSION_BARRIER(I) = DIFF_BINDING_RATIO_SURF*BINDING_ENERGY(I)
                  else if (species_name(i) (1:1) == "K") then
                     DIFFUSION_BARRIER(I) = DIFF_BINDING_RATIO_MANT*BINDING_ENERGY(I)
                  end if
               end if
            end if
         end do
      end do

      ! Set up constants, quantum rate info===================================
      do I = 1, nb_species
         VIBRATION_FREQUENCY(I) = 0.0d0
         ! TUNNELING_RATE_TYPE_1(I)=0.d0
         TUNNELING_RATE_TYPE_2(I) = 0.0d0
         ! ------ For species which have been assigned surface info, SMASS=/=0
         if (SMASS(I) /= 0) then
            SMA = dble(SMASS(I))
            ! --------- Set characteristic frequency
            VIBRATION_FREQUENCY(I) = sqrt(2.0d0*K_B/PI/PI/AMU*SURFACE_SITE_DENSITY*BINDING_ENERGY(I)/SMA)
            ! --------- Set quantum rates
            TUNNELING_RATE_TYPE_2(I) = VIBRATION_FREQUENCY(I)* &
                                       exp(-2.0d0*DIFFUSION_BARRIER_THICKNESS/H_BARRE*sqrt(2.0d0*AMU*SMA*K_B*DIFFUSION_BARRIER(I)))
            TUNNELING_RATE_TYPE_2_H(I) = VIBRATION_FREQUENCY(I)* &
                                         exp(-2.0d0*DIFFUSION_BARRIER_THICKNESS/H_BARRE*sqrt(2.0d0*AMU*K_B*DIFFUSION_BARRIER(I)))
         end if
      end do

      ! === Cycle all reactions
      do J = 1, nb_reactions

         branching_ratio(J) = 1.0d0
         reactant_1_idx(J) = 0
         reactant_2_idx(J) = 0

         do I = 1, nb_species
            if (REACTION_COMPOUNDS_NAMES(1, J) == species_name(I)) reactant_1_idx(J) = I
            if (REACTION_COMPOUNDS_NAMES(2, J) == species_name(I)) reactant_2_idx(J) = I
         end do

         ! === ITYPE 14 (surface reactions) and 30 (Eley-Rideal) - SURFACE REACTIONS
         if (REACTION_TYPE(J) == 14 .or. REACTION_TYPE(J) == 21 .or. REACTION_TYPE(J) == 30 .or. REACTION_TYPE(J) == 89 .or. REACTION_TYPE(J) == 90) then
            NPATH = 0

            ! ------ Check for branching
            do K = 1, nb_reactions
               if (REACTION_TYPE(K) == REACTION_TYPE(J)) then
                  if (((REACTION_COMPOUNDS_NAMES(1, J) == REACTION_COMPOUNDS_NAMES(1, K)) .and. &
                       (REACTION_COMPOUNDS_NAMES(2, J) == REACTION_COMPOUNDS_NAMES(2, K))) .or. &
                      ((REACTION_COMPOUNDS_NAMES(2, J) == REACTION_COMPOUNDS_NAMES(1, K)) .and. &
                       (REACTION_COMPOUNDS_NAMES(1, J) == REACTION_COMPOUNDS_NAMES(2, K)))) then
                     if (REACTION_COMPOUNDS_NAMES(4, K) (:1) == 'J          ' .and. &
                         REACTION_COMPOUNDS_NAMES(5, K) == '           ') NPATH = NPATH + 1
                     if (REACTION_COMPOUNDS_NAMES(4, K) (:1) == 'J          ' .and. &
                         REACTION_COMPOUNDS_NAMES(5, K) (:1) == 'J          ') NPATH = NPATH + 1
                     if (REACTION_COMPOUNDS_NAMES(4, K) (:1) == 'K          ') NPATH = NPATH + 1
                  end if
               end if
            end do

            if ((REACTION_COMPOUNDS_NAMES(1, J) == 'JH2        ') .and. (REACTION_COMPOUNDS_NAMES(2, J) == 'JH2        ') .and. &
                (REACTION_COMPOUNDS_NAMES(4, J) == 'JH2        ') .and. (REACTION_COMPOUNDS_NAMES(5, J) == 'H2         ')) NPATH = 1

            ! ------ Branching ratio
            if (NPATH == 0) then
               branching_ratio(J) = 0.0d0
            else
               !For Eley-Rideal reactions
               if (REACTION_COMPOUNDS_NAMES(1, J) == "JC-H2O     " .and. REACTION_COMPOUNDS_NAMES(2, J) == "JH         ") then
                  if (is_er_cir == 1) then
                     if (REACTION_COMPOUNDS_NAMES(4, J) == "JCH2OH     " .or. REACTION_COMPOUNDS_NAMES(4, J) == "CH2OH      ") then
                        branching_ratio(J) = branching_ratio(J)*0.490d+00
                     end if
                     if (REACTION_COMPOUNDS_NAMES(4, J) == "JCH3O      " .or. REACTION_COMPOUNDS_NAMES(4, J) == "CH3O       ") then
                        branching_ratio(J) = branching_ratio(J)*0.490d+00
                     end if
                     if (REACTION_COMPOUNDS_NAMES(4, J) == "JCH-H2O    ") then
                        branching_ratio(J) = branching_ratio(J)*0.01d+00
                     end if
                     if (REACTION_COMPOUNDS_NAMES(4, J) == "JH2O       " .and. REACTION_COMPOUNDS_NAMES(5, J) == "CH         ") then
                        branching_ratio(J) = branching_ratio(J)*0.01d+00
                     end if
                  end if
               else if (REACTION_COMPOUNDS_NAMES(1, J) == "JC-CH3OH   " .and. REACTION_COMPOUNDS_NAMES(2, J) == "JH         ") then
                  if (is_er_cir == 1) then
                     if (REACTION_COMPOUNDS_NAMES(4, J) == "JCH3OCH2   " .or. REACTION_COMPOUNDS_NAMES(4, J) == "CH3OCH2    ") then
                        branching_ratio(J) = branching_ratio(J)*0.98d+00
                     end if
                     if (REACTION_COMPOUNDS_NAMES(4, J) == "JCH-CH3OH  ") then
                        branching_ratio(J) = branching_ratio(J)*0.01d+00
                     end if
                     if (REACTION_COMPOUNDS_NAMES(4, J) == "JCH3OH     " .and. REACTION_COMPOUNDS_NAMES(5, J) == "CH         ") then
                        branching_ratio(J) = branching_ratio(J)*0.01d+00
                     end if
                  end if
               else if (REACTION_COMPOUNDS_NAMES(1, J) == "JC-CO2     " .and. REACTION_COMPOUNDS_NAMES(2, J) == "JH         ") then
                  if (is_er_cir == 1) then
                     if (REACTION_COMPOUNDS_NAMES(4, J) == "JHCOCO     " .or. REACTION_COMPOUNDS_NAMES(4, J) == "HCOCO      ") then
                        branching_ratio(J) = branching_ratio(J)*0.00d+00
                     end if
                     if (REACTION_COMPOUNDS_NAMES(4, J) == "JHCO       " .or. REACTION_COMPOUNDS_NAMES(4, J) == "HCO        ") then
                        branching_ratio(J) = branching_ratio(J)*0.98d+00
                     end if
                     if (REACTION_COMPOUNDS_NAMES(4, J) == "JCH-CO2    ") then
                        branching_ratio(J) = branching_ratio(J)*0.01d+00
                     end if
                     if (REACTION_COMPOUNDS_NAMES(4, J) == "JCO2       " .and. REACTION_COMPOUNDS_NAMES(5, J) == "CH         ") then
                        branching_ratio(J) = branching_ratio(J)*0.01d+00
                     end if
                  end if
               else if (REACTION_COMPOUNDS_NAMES(1, J) == "JC-NH3     " .and. REACTION_COMPOUNDS_NAMES(2, J) == "JH         ") then
                  if (is_er_cir == 1) then
                     if (REACTION_COMPOUNDS_NAMES(4, J) == "JCH2NH2    " .or. REACTION_COMPOUNDS_NAMES(4, J) == "CH2NH2     ") then
                        branching_ratio(J) = branching_ratio(J)*0.98d+00
                     end if
                     if (REACTION_COMPOUNDS_NAMES(4, J) == "JCH-NH3    ") then
                        branching_ratio(J) = branching_ratio(J)*0.01d+00
                     end if
                     if (REACTION_COMPOUNDS_NAMES(4, J) == "JNH3       " .and. REACTION_COMPOUNDS_NAMES(5, J) == "CH         ") then
                        branching_ratio(J) = branching_ratio(J)*0.01d+00
                     end if
                  end if
               else if (REACTION_COMPOUNDS_NAMES(1, J) == "JH         " .and. REACTION_COMPOUNDS_NAMES(2, J) == "JO-CO      ") then
                  if (is_er_cir == 1) then
                     if (REACTION_COMPOUNDS_NAMES(4, J) == "JHOCO      " .or. REACTION_COMPOUNDS_NAMES(4, J) == "HOCO       ") then
                        branching_ratio(J) = branching_ratio(J)*0.19d+00
                     end if
                     if (REACTION_COMPOUNDS_NAMES(4, J) == "JH         " .and. REACTION_COMPOUNDS_NAMES(5, J) == "JCO2       ") then
                        branching_ratio(J) = branching_ratio(J)*0.60d+00
                     end if
                     if (REACTION_COMPOUNDS_NAMES(4, J) == "JOH        " .and. REACTION_COMPOUNDS_NAMES(5, J) == "JCO        ") then
                        branching_ratio(J) = branching_ratio(J)*0.20d+00
                     end if
                     if (REACTION_COMPOUNDS_NAMES(4, J) == "JCO        " .and. REACTION_COMPOUNDS_NAMES(5, J) == "OH         ") then
                        branching_ratio(J) = branching_ratio(J)*0.01d+00
                     end if
                  end if

                  !Added by Thomas VIDAL (26/02/16) HNCS and HNCO network developed by JC Loison
               else if (REACTION_COMPOUNDS_NAMES(1, J) == "JH         " .and. REACTION_COMPOUNDS_NAMES(2, J) == "JHOCO      ") then
                  if (REACTION_COMPOUNDS_NAMES(4, J) == "JHCOOH     " .or. REACTION_COMPOUNDS_NAMES(4, J) == "HCOOH      ") then
                     branching_ratio(J) = branching_ratio(J)*0.10d+00
                  end if
                  if (REACTION_COMPOUNDS_NAMES(4, J) == "JH2        " .and. REACTION_COMPOUNDS_NAMES(5, J) == "JCO2       ") then
                     branching_ratio(J) = branching_ratio(J)*0.70d+00
                  end if
                  if (REACTION_COMPOUNDS_NAMES(4, J) == "JH2O        " .and. REACTION_COMPOUNDS_NAMES(5, J) == "JCO        ") then
                     branching_ratio(J) = branching_ratio(J)*0.20d+00
                  end if
               else if (REACTION_COMPOUNDS_NAMES(1, J) == "JN         " .and. REACTION_COMPOUNDS_NAMES(2, J) == "JHCO       ") then
                  if (REACTION_COMPOUNDS_NAMES(4, J) == "JHNCO      " .or. REACTION_COMPOUNDS_NAMES(4, J) == "HNCO        ") then
                     branching_ratio(J) = branching_ratio(J)*0.80d+00
                  end if
                  if (REACTION_COMPOUNDS_NAMES(4, J) == "JHOCN      " .or. REACTION_COMPOUNDS_NAMES(4, J) == "HOCN        ") then
                     branching_ratio(J) = branching_ratio(J)*0.20d+00
                  end if
               else if (REACTION_COMPOUNDS_NAMES(1, J) == "JNH2CS     " .and. REACTION_COMPOUNDS_NAMES(2, J) == "JH         ") then
                  if (REACTION_COMPOUNDS_NAMES(4, J) == "JNH2CHS    " .or. REACTION_COMPOUNDS_NAMES(4, J) == "NH2CHS      ") then
                     branching_ratio(J) = branching_ratio(J)*0.50d+00
                  end if
                  if (REACTION_COMPOUNDS_NAMES(4, J) == "JNH3       " .and. REACTION_COMPOUNDS_NAMES(5, J) == "JCS        ") then
                     branching_ratio(J) = branching_ratio(J)*0.30d+00
                  end if
                  if (REACTION_COMPOUNDS_NAMES(4, J) == "JHNCS      " .and. REACTION_COMPOUNDS_NAMES(5, J) == "JH2        ") then
                     branching_ratio(J) = branching_ratio(J)*0.20d+00
                  end if
               else if (REACTION_COMPOUNDS_NAMES(1, J) == "JO         " .and. REACTION_COMPOUNDS_NAMES(2, J) == "JHCS       ") then
                  if (REACTION_COMPOUNDS_NAMES(4, J) == "JOCS       " .and. REACTION_COMPOUNDS_NAMES(5, J) == "JH         ") then
                     branching_ratio(J) = branching_ratio(J)*0.60d+00
                  end if
                  if (REACTION_COMPOUNDS_NAMES(4, J) == "JCO        " .and. REACTION_COMPOUNDS_NAMES(5, J) == "JHS        ") then
                     branching_ratio(J) = branching_ratio(J)*0.40d+00
                  end if
               else if (REACTION_COMPOUNDS_NAMES(1, J) == "JS         " .and. REACTION_COMPOUNDS_NAMES(2, J) == "JHCO       ") then
                  if (REACTION_COMPOUNDS_NAMES(4, J) == "JOCS       " .and. REACTION_COMPOUNDS_NAMES(5, J) == "JH         ") then
                     branching_ratio(J) = branching_ratio(J)*0.60d+00
                  end if
                  if (REACTION_COMPOUNDS_NAMES(4, J) == "JCO        " .and. REACTION_COMPOUNDS_NAMES(5, J) == "JHS        ") then
                     branching_ratio(J) = branching_ratio(J)*0.40d+00
                  end if
               else if (REACTION_COMPOUNDS_NAMES(1, J) == "JNH2CO     " .and. REACTION_COMPOUNDS_NAMES(2, J) == "JH         ") then
                  if (REACTION_COMPOUNDS_NAMES(4, J) == "JNH2CHO    " .or. REACTION_COMPOUNDS_NAMES(4, J) == "NH2CHO      ") then
                     branching_ratio(J) = branching_ratio(J)*0.50d+00
                  end if
                  if (REACTION_COMPOUNDS_NAMES(4, J) == "JNH3       " .and. REACTION_COMPOUNDS_NAMES(5, J) == "JCO        ") then
                     branching_ratio(J) = branching_ratio(J)*0.30d+00
                  end if
                  if (REACTION_COMPOUNDS_NAMES(4, J) == "JHNCO      " .and. REACTION_COMPOUNDS_NAMES(5, J) == "JH2        ") then
                     branching_ratio(J) = branching_ratio(J)*0.20d+00
                  end if

                  !Added by Valentine Wakelam for C3Hx (july 2016)
               else if (REACTION_COMPOUNDS_NAMES(1, J) == "JH         " .and. REACTION_COMPOUNDS_NAMES(2, J) == "JC3        ") then
                  if (REACTION_COMPOUNDS_NAMES(4, J) == "Jl-C3H     " .or. REACTION_COMPOUNDS_NAMES(4, J) == "l-C3H      ") then
                     branching_ratio(J) = branching_ratio(J)*0.40d+00
                  end if
                  if (REACTION_COMPOUNDS_NAMES(4, J) == "Jc-C3H     " .or. REACTION_COMPOUNDS_NAMES(4, J) == "c-C3H      ") then
                     branching_ratio(J) = branching_ratio(J)*0.60d+00
                  end if
               else if (REACTION_COMPOUNDS_NAMES(1, J) == "JH         " .and. REACTION_COMPOUNDS_NAMES(2, J) == "Jl-C3H     ") then
                  if (REACTION_COMPOUNDS_NAMES(4, J) == "Jl-C3H2    " .or. REACTION_COMPOUNDS_NAMES(4, J) == "l-C3H2     ") then
                     branching_ratio(J) = branching_ratio(J)*0.20d+00
                  end if
                  if (REACTION_COMPOUNDS_NAMES(4, J) == "Jc-C3H2    " .or. REACTION_COMPOUNDS_NAMES(4, J) == "c-C3H2     ") then
                     branching_ratio(J) = branching_ratio(J)*0.80d+00
                  end if
               else if (REACTION_COMPOUNDS_NAMES(1, J) == "JH         " .and. REACTION_COMPOUNDS_NAMES(2, J) == "Jc-C3H     ") then
                  if (REACTION_COMPOUNDS_NAMES(4, J) == "Jl-C3H2    " .or. REACTION_COMPOUNDS_NAMES(4, J) == "l-C3H2     ") then
                     branching_ratio(J) = branching_ratio(J)*0.20d+00
                  end if
                  if (REACTION_COMPOUNDS_NAMES(4, J) == "Jc-C3H2    " .or. REACTION_COMPOUNDS_NAMES(4, J) == "c-C3H2     ") then
                     branching_ratio(J) = branching_ratio(J)*0.80d+00
                  end if
               else if (REACTION_COMPOUNDS_NAMES(1, J) == "JO         " .and. REACTION_COMPOUNDS_NAMES(2, J) == "JCH3CHCH2  ") then
                  if (REACTION_COMPOUNDS_NAMES(4, J) == "Jc-C3H6O   " .or. REACTION_COMPOUNDS_NAMES(4, J) == "c-C3H6O    ") then
                     branching_ratio(J) = branching_ratio(J)*0.60d+00
                  end if
                  if (REACTION_COMPOUNDS_NAMES(4, J) == "JC2H5CHO   " .or. REACTION_COMPOUNDS_NAMES(4, J) == "C2H5CHO    ") then
                     branching_ratio(J) = branching_ratio(J)*0.40d+00
                  end if
               else if (REACTION_COMPOUNDS_NAMES(1, J) == "KH         " .and. REACTION_COMPOUNDS_NAMES(2, J) == "KC3        ") then
                  if (REACTION_COMPOUNDS_NAMES(4, J) == "Kl-C3H     ") then
                     branching_ratio(J) = branching_ratio(J)*0.40d+00
                  end if
                  if (REACTION_COMPOUNDS_NAMES(4, J) == "Kc-C3H     ") then
                     branching_ratio(J) = branching_ratio(J)*0.60d+00
                  end if
               else if (REACTION_COMPOUNDS_NAMES(1, J) == "KH         " .and. REACTION_COMPOUNDS_NAMES(2, J) == "Kl-C3H     ") then
                  if (REACTION_COMPOUNDS_NAMES(4, J) == "Kl-C3H2    ") then
                     branching_ratio(J) = branching_ratio(J)*0.20d+00
                  end if
                  if (REACTION_COMPOUNDS_NAMES(4, J) == "Kc-C3H2    ") then
                     branching_ratio(J) = branching_ratio(J)*0.80d+00
                  end if
               else if (REACTION_COMPOUNDS_NAMES(1, J) == "KH         " .and. REACTION_COMPOUNDS_NAMES(2, J) == "Kc-C3H     ") then
                  if (REACTION_COMPOUNDS_NAMES(4, J) == "Kl-C3H2    ") then
                     branching_ratio(J) = branching_ratio(J)*0.20d+00
                  end if
                  if (REACTION_COMPOUNDS_NAMES(4, J) == "Kc-C3H2    ") then
                     branching_ratio(J) = branching_ratio(J)*0.80d+00
                  end if
               else if (REACTION_COMPOUNDS_NAMES(1, J) == "KO         " .and. REACTION_COMPOUNDS_NAMES(2, J) == "KCH3CHCH2  ") then
                  if (REACTION_COMPOUNDS_NAMES(4, J) == "Kc-C3H6O   ") then
                     branching_ratio(J) = branching_ratio(J)*0.60d+00
                  end if
                  if (REACTION_COMPOUNDS_NAMES(4, J) == "KC2H5CHO   ") then
                     branching_ratio(J) = branching_ratio(J)*0.40d+00
                  end if
               else
                  branching_ratio(J) = branching_ratio(J)/dble(NPATH)
               end if
            end if

            ! END OF COMPUTATION OF BRANCHING RATIOS

            ! ------ Factor of 2 for same species reactions
            if (reactant_1_idx(J) == reactant_2_idx(J)) branching_ratio(J) = branching_ratio(J)/2.0d0

            !----------------Developpement ------------------------------

            ! ------ Calculate evaporation fraction

            ! looking if there are evaporation channels of the surface reaction
            ! NEVAP is only tested to see if not zero if zero EVFRAC = 0)

            ! Saving indices of species contained in the reaction
            ! March 2025 VW why is there a test on X? Why do we also store the id for
            ! the non evaporated reactions???

            if (REACTION_TYPE(J) == 14) then

               N4 = 0
               N5 = 0
               N6 = 0

               do I = 1 + 1, nb_species
                  if (REACTION_COMPOUNDS_NAMES(4, J) (:1) == 'J          ') then
                     if (REACTION_COMPOUNDS_NAMES(4, J) == species_name(I)) N4 = I
                     if (REACTION_COMPOUNDS_NAMES(5, J) == species_name(I)) N5 = I
                     if (REACTION_COMPOUNDS_NAMES(6, J) == species_name(I)) N6 = I
                  end if
               end do

               ! In case there is no evaporation channel, we set default values
               if (is_chem_des == 0) then
                  EVFRAC_0(J) = 0.0D0
                  !EVFRAC_0(index_nevap) = 0.D0
                  if (REACTION_COMPOUNDS_NAMES(4, J) (:1) == 'J          ') EVFRAC_0(J) = 1.0D0
                  ! if ((REACTION_COMPOUNDS_NAMES(4, J)(:1) == 'J          ').and.&
                  if ((REACTION_COMPOUNDS_NAMES(5, J) (:1) /= 'J          ') .and. &
                      (REACTION_COMPOUNDS_NAMES(5, J) /= '           ')) EVFRAC_0(J) = 0.0D0
               end if

               ! Computing the enthalpy of reaction for the computation of the
               ! evaporation fraction. Used for all three formula of evaporation. The
               ! activation barrier of the reaction is removed from the enthalpy

               if (N4 /= 0) then
                  DHFSUM = FORMATION_ENTHALPY(reactant_1_idx(J)) + FORMATION_ENTHALPY(reactant_2_idx(J)) - &
                           FORMATION_ENTHALPY(N4)
                  if (N5 /= 0) DHFSUM = DHFSUM - FORMATION_ENTHALPY(N5)

                  ! ------ Convert from kcal to J, from J to K
                  DHFSUM = DHFSUM*4.184d03/1.38054D-23
                  ! ------ Convert from #moles-1 to #reactions-1
                  DHFSUM = DHFSUM/AVOGADRO

                  ! Removing the activation energy of the reaction in case of
                  ! reaction with barrier

                  DHFSUM = DHFSUM - RATE_C(J)

                  ! Computing the number of atoms in the product (used for both Garrod and Minissale formula).
                  ATOMS = 0
                  do K = 1, NB_PRIME_ELEMENTS
                     if (N4 /= 0) ATOMS = ATOMS + species_composition(K, N4)
                  end do

                  ! First, we check if there are evaporation pathways for this reaction
                  NEVAP = 0
                  index_nevap = 0
                  index_nevap2 = 0
                  index_nevap3 = 0
                  index_nevap4 = 0

                  if ((RATE_A(J) /= 0.0d0) .and. (N5 == 0)) then

                     ! Looking for the evaporation channels in case there is only one product
                     ! J index is the reaction without evaporation while index_nevap is the one
                     ! with evaoration
                     do K = 1, nb_reactions
                        if ((REACTION_COMPOUNDS_NAMES(1, J) == REACTION_COMPOUNDS_NAMES(1, K)) .and. &
                            (REACTION_COMPOUNDS_NAMES(2, J) == REACTION_COMPOUNDS_NAMES(2, K)) .and. &
                            (REACTION_COMPOUNDS_NAMES(4, J) (2:) == REACTION_COMPOUNDS_NAMES(4, K)) .and. &
                            (REACTION_COMPOUNDS_NAMES(5, J) (2:) == REACTION_COMPOUNDS_NAMES(5, K)) .and. &
                            (REACTION_COMPOUNDS_NAMES(6, J) (2:) == REACTION_COMPOUNDS_NAMES(6, K)) .and. &
                            (REACTION_COMPOUNDS_NAMES(4, K) (:1) /= 'J          ')) then

                           NEVAP = NEVAP + 1
                           index_nevap = K
                        end if
                     end do

                     ! In case there is no evaporation channel, we set default values
                     if (NEVAP == 0) then
                        EVFRAC_0(J) = 1.0D0
                        EVFRAC_CD1(J) = 1.0D0
                        EVFRAC_CD2_water(J) = 1.0D0
                        EVFRAC_CD2_bare(J) = 1.0D0
                        EVFRAC_CD3(J) = 1.0D0
                     end if

                     ! Entering the test for the chemical desorption of Garrod et al. (2007)
                     if (is_chem_des == 1 .and. index_nevap /= 0) then

                        SUM2 = 1.0d0 - (BINDING_ENERGY(N4)/DHFSUM)
                        if (ATOMS == 2) SUM2 = SUM2**(3*ATOMS - 5)
                        if (ATOMS > 2) SUM2 = SUM2**(3*ATOMS - 6)
                        SUM2 = VIB_TO_DISSIP_FREQ_RATIO*SUM2
                        EVFRAC_CD1(index_nevap) = SUM2/(1.0D0 + SUM2)
                        EVFRAC_CD1(J) = 1.0d0 - EVFRAC_CD1(index_nevap)

                        ! putting the evaporation to zero in case there is no value for the enthalpies
                        ! of species or that it is an endothermic reaction
                        if ((FORMATION_ENTHALPY(reactant_1_idx(J)) <= -999.0) .or. &
                            (FORMATION_ENTHALPY(reactant_2_idx(J)) <= -999.0) &
                            .or. (FORMATION_ENTHALPY(N4) <= -999.0) .or. (DHFSUM <= 0.0D0)) then
                           EVFRAC_CD1(index_nevap) = 0.0D0
                           EVFRAC_CD1(J) = 1.0d0
                        end if
                     end if

                     ! Entering the test for the chemical desorption of Minisalle et al.
                     if (is_chem_des == 2 .and. index_nevap /= 0) then

                        SUM1 = ((120.0D0 - SPECIES_MASS(N4))**2.0D0/(120.0D0 + SPECIES_MASS(N4))**2.0D0)*DHFSUM/3.0d0/ATOMS
                        ! Formalism for bare grains. The code automatically switches from one to the other
                        ! depending on the number of monolayers (4)
                        EVFRAC_CD2_bare(index_nevap) = exp(-BINDING_ENERGY(N4)/SUM1)
                        ! For water ices, we use the recommendation from Minissale:
                        EVFRAC_CD2_water(index_nevap) = exp(-BINDING_ENERGY(N4)/SUM1)/10.0D0

                        ! Since Minissale formalism is based on experiments, we are using the
                        ! experimental values for the studied systems.
                        if (REACTION_COMPOUNDS_NAMES(1, index_nevap) == "JH         " .and. &
                            REACTION_COMPOUNDS_NAMES(2, index_nevap) == "JO         ") then
                           EVFRAC_CD2_water(index_nevap) = 0.3D0
                        end if
                        if (REACTION_COMPOUNDS_NAMES(1, index_nevap) == "JH         " .and. &
                            REACTION_COMPOUNDS_NAMES(2, index_nevap) == "JOH        ") then
                           EVFRAC_CD2_water(index_nevap) = 0.25D0
                        end if
                        if (REACTION_COMPOUNDS_NAMES(1, index_nevap) == "JN         " .and. &
                            REACTION_COMPOUNDS_NAMES(2, index_nevap) == "JN         ") then
                           EVFRAC_CD2_water(index_nevap) = 0.5D0
                        end if
                        ! Setting the values for the non evaporation channel
                        EVFRAC_CD2_bare(J) = 1.0d0 - EVFRAC_CD2_bare(index_nevap)
                        EVFRAC_CD2_water(J) = 1.0d0 - EVFRAC_CD2_water(index_nevap)

                        ! putting the evaporation to zero in case there is no value for the enthalpies
                        ! of species or that it is an endothermic reaction
                        if ((FORMATION_ENTHALPY(reactant_1_idx(J)) <= -999.0) .or. &
                            (FORMATION_ENTHALPY(reactant_2_idx(J)) <= -999.0) .or. &
                            (FORMATION_ENTHALPY(N4) <= -999.0) .or. (DHFSUM <= 0.0D0)) then
                           EVFRAC_CD2_bare(index_nevap) = 0.0D0
                           EVFRAC_CD2_bare(J) = 1.0d0
                           EVFRAC_CD2_water(index_nevap) = 0.0D0
                           EVFRAC_CD2_water(J) = 1.0d0
                        end if
                     end if

                     ! Entering the test for the chemical desorption of Fredon et al.
                     if (is_chem_des == 3 .and. index_nevap /= 0) then
                        ! The evaporation fractions are EVFRAC_CD3 and EVFRAC_CD3_2prods.
                        ! They are also computed for the case where there are two products.
                        ! For reactions producing only one species

                        ! Only one product:
                        EVFRAC_CD3(index_nevap) = 0.5D0*(1.0D0 - exp(-(fraction_enthalpy1*DHFSUM - BINDING_ENERGY(N4))/ &
                                                                     (3.0D0*BINDING_ENERGY(N4))))
                        EVFRAC_CD3(J) = 1 - EVFRAC_CD3(index_nevap)

                        ! putting the evaporation to zero in case there is no value for the enthalpies
                        ! of species or that it is an endothermic reaction
                        if ((FORMATION_ENTHALPY(reactant_1_idx(J)) <= -999.0) .or. &
                            (FORMATION_ENTHALPY(reactant_2_idx(J)) <= -999.0 .or. (DHFSUM <= 0.0D0)) &
                            .or. (FORMATION_ENTHALPY(N4) <= -999.0) .or. (EVFRAC_CD3(J) <= 0.0D0)) then
                           EVFRAC_CD3(index_nevap) = 0.0D0
                           EVFRAC_CD3(J) = 1.0d0
                        end if
                     end if
                  end if

                  ! Looking for reactions with 2 products that has desorption. There are four possible
                  ! channels.
                  if ((N5 /= 0) .and. (N6 == 0)) then
                     if ((REACTION_COMPOUNDS_NAMES(4, J) (:1) == 'J          ') .and. &
                         (REACTION_COMPOUNDS_NAMES(5, J) (:1) == 'J          ') .and. (RATE_A(J) /= 0.0d0)) then

                        do K = 1, nb_reactions
                           if ((REACTION_COMPOUNDS_NAMES(1, J) == REACTION_COMPOUNDS_NAMES(1, K)) .and. &
                               (REACTION_COMPOUNDS_NAMES(2, J) == REACTION_COMPOUNDS_NAMES(2, K)) .and. &
                               (REACTION_COMPOUNDS_NAMES(4, J) == REACTION_COMPOUNDS_NAMES(4, K)) .and. &
                               (REACTION_COMPOUNDS_NAMES(5, J) (2:) == REACTION_COMPOUNDS_NAMES(5, K)) .and. &
                               (REACTION_COMPOUNDS_NAMES(6, J) == REACTION_COMPOUNDS_NAMES(6, K)) .and. &
                               (REACTION_COMPOUNDS_NAMES(4, K) (:1) == 'J          ') .and. &
                               (REACTION_COMPOUNDS_NAMES(5, K) (:1) /= 'J          ')) then
                              NEVAP = NEVAP + 1
                              index_nevap2 = K
                           end if
                           if ((REACTION_COMPOUNDS_NAMES(1, J) == REACTION_COMPOUNDS_NAMES(1, K)) .and. &
                               (REACTION_COMPOUNDS_NAMES(2, J) == REACTION_COMPOUNDS_NAMES(2, K)) .and. &
                               (REACTION_COMPOUNDS_NAMES(4, J) (2:) == REACTION_COMPOUNDS_NAMES(4, K)) .and. &
                               (REACTION_COMPOUNDS_NAMES(5, J) == REACTION_COMPOUNDS_NAMES(5, K)) .and. &
                               (REACTION_COMPOUNDS_NAMES(6, J) == REACTION_COMPOUNDS_NAMES(6, K)) .and. &
                               (REACTION_COMPOUNDS_NAMES(4, K) (:1) /= 'J          ') .and. &
                               (REACTION_COMPOUNDS_NAMES(5, K) (:1) == 'J          ')) then
                              NEVAP = NEVAP + 1
                              index_nevap3 = K
                           end if
                           if ((REACTION_COMPOUNDS_NAMES(1, J) == REACTION_COMPOUNDS_NAMES(1, K)) .and. &
                               (REACTION_COMPOUNDS_NAMES(2, J) == REACTION_COMPOUNDS_NAMES(2, K)) .and. &
                               (REACTION_COMPOUNDS_NAMES(4, J) (2:) == REACTION_COMPOUNDS_NAMES(4, K)) .and. &
                               (REACTION_COMPOUNDS_NAMES(5, J) (2:) == REACTION_COMPOUNDS_NAMES(5, K)) .and. &
                               (REACTION_COMPOUNDS_NAMES(6, J) == REACTION_COMPOUNDS_NAMES(6, K)) .and. &
                               (REACTION_COMPOUNDS_NAMES(4, K) (:1) /= 'J          ') .and. &
                               (REACTION_COMPOUNDS_NAMES(5, K) (:1) /= 'J          ')) then
                              NEVAP = NEVAP + 1
                              index_nevap4 = K
                           end if
                        end do

                        ! If there is no evaporation channel
                        if (NEVAP == 0) then
                           EVFRAC_CD1(J) = 1.0D0
                           EVFRAC_CD2_water(J) = 1.0D0
                           EVFRAC_CD2_bare(J) = 1.0D0
                           EVFRAC_CD3(J) = 1.0D0
                        end if

                        ! If there are evaporation channels
                        if (NEVAP /= 0 .and. index_nevap2 > 0) then
                           ! By default, we compute the fractions of evaporation using Fredon's formula
                           ! If the computed values are negative, it means that the reaction does
                           ! not produce enough energy for evaporation and the values are set to zero
                           EVFRAC_CD3_2prods(1, index_nevap2) = 0.5D0*(1.0D0 - exp(-(fraction_enthalpy2*SPECIES_MASS(N4)/ &
                                                                                     (SPECIES_MASS(N4) + SPECIES_MASS(N5)) &
                                                                                     *DHFSUM - BINDING_ENERGY(N4))/(3.0D0*BINDING_ENERGY(N4))))
                           if (EVFRAC_CD3_2prods(1, index_nevap2) <= 0.0D0) EVFRAC_CD3_2prods(1, index_nevap2) = 0.0D0
                           EVFRAC_CD3_2prods(2, index_nevap3) = 0.5D0*(1.0D0 - exp(-(fraction_enthalpy2*SPECIES_MASS(N5)/ &
                                                                                     (SPECIES_MASS(N4) + SPECIES_MASS(N5)) &
                                                                                     *DHFSUM - BINDING_ENERGY(N5))/(3.0D0*BINDING_ENERGY(N5))))
                           if (EVFRAC_CD3_2prods(2, index_nevap3) <= 0.0D0) EVFRAC_CD3_2prods(2, index_nevap3) = 0.0D0

                           EVFRAC_CD3(J) = 1.0D0 - (EVFRAC_CD3_2prods(2, index_nevap3) + EVFRAC_CD3_2prods(1, index_nevap2) - &
                                                    EVFRAC_CD3_2prods(1, index_nevap2)*EVFRAC_CD3_2prods(2, index_nevap3))
                           if (index_nevap3 /= 0) EVFRAC_CD3(index_nevap3) = EVFRAC_CD3_2prods(1, index_nevap2) - &
                                                                             EVFRAC_CD3_2prods(1, index_nevap2)* &
                                                                             EVFRAC_CD3_2prods(2, index_nevap3)
                           if (index_nevap2 /= 0) EVFRAC_CD3(index_nevap2) = EVFRAC_CD3_2prods(2, index_nevap3) - &
                                                                             EVFRAC_CD3_2prods(1, index_nevap2) &
                                                                             *EVFRAC_CD3_2prods(2, index_nevap3)
                           if (index_nevap4 /= 0) EVFRAC_CD3(index_nevap4) = EVFRAC_CD3_2prods(1, index_nevap2)* &
                                                                             EVFRAC_CD3_2prods(2, index_nevap3)

                           if ((FORMATION_ENTHALPY(reactant_1_idx(J)) <= -999.0) .or. &
                               (FORMATION_ENTHALPY(reactant_2_idx(J)) <= -999.0) &
                               .or. (FORMATION_ENTHALPY(N4) <= -999.0) .or. (DHFSUM <= 0.0D0)) then
                              EVFRAC_CD3(J) = 1.0D0
                              if (index_nevap2 /= 0) EVFRAC_CD3(index_nevap2) = 0.0D0
                              if (index_nevap3 /= 0) EVFRAC_CD3(index_nevap3) = 0.0D0
                              if (index_nevap4 /= 0) EVFRAC_CD3(index_nevap4) = 0.0D0
                           end if

                           ! in the case of the two other formalisms, the evaporation is set to
                           ! zero because both of them assume that there is no
                           ! evaporation in case the energy is distributed over the two products
                           if (is_chem_des /= 3) then
                              EVFRAC_CD1(J) = 1.0D0
                              if (index_nevap2 /= 0) EVFRAC_CD1(index_nevap2) = 0.0D0
                              if (index_nevap3 /= 0) EVFRAC_CD1(index_nevap3) = 0.0D0
                              if (index_nevap4 /= 0) EVFRAC_CD1(index_nevap4) = 0.0D0
                              EVFRAC_CD2_water(J) = 1.0D0
                              if (index_nevap2 /= 0) EVFRAC_CD2_water(index_nevap2) = 0.0D0
                              if (index_nevap3 /= 0) EVFRAC_CD2_water(index_nevap3) = 0.0D0
                              if (index_nevap4 /= 0) EVFRAC_CD2_water(index_nevap4) = 0.0D0
                              EVFRAC_CD2_bare(J) = 1.0D0
                              if (index_nevap2 /= 0) EVFRAC_CD2_bare(index_nevap2) = 0.0D0
                              if (index_nevap3 /= 0) EVFRAC_CD2_bare(index_nevap3) = 0.0D0
                              if (index_nevap4 /= 0) EVFRAC_CD2_bare(index_nevap4) = 0.0D0
                           end if
                        end if
                     end if
                  end if
               end if

               ! In principle, the reactions with K do not contain any evaporation channels but
               ! I have found some mistakes in the code so by default, I put them to zero here in case.
               if ((REACTION_COMPOUNDS_NAMES(1, J) (:1) == 'K          ') .and. &
                   ((REACTION_COMPOUNDS_NAMES(4, J) (:1) /= 'K          '))) then
                  EVFRAC_CD1(J) = 0.0D0
                  EVFRAC_CD2_water(J) = 0.0D0
                  EVFRAC_CD2_bare(J) = 0.0D0
                  EVFRAC_CD3(J) = 0.0D0
               end if

               ! The non evaporative 3-body products are set to 1 by default
               if (REACTION_COMPOUNDS_NAMES(6, J) (:1) == 'J          ') then
                  EVFRAC_CD1(J) = 1.0D0
                  EVFRAC_CD2_water(J) = 1.0D0
                  EVFRAC_CD2_bare(J) = 1.0D0
                  EVFRAC_CD3(J) = 1.0D0
               end if

               ! The reactions with 3 products are not evaporated. In case there is such reaction,
               ! I put it to zero.
               if ((REACTION_COMPOUNDS_NAMES(6, J) (:1) /= 'J          ') .and. &
                   (REACTION_COMPOUNDS_NAMES(6, J) (:1) /= '           ')) then
                  EVFRAC_CD1(J) = 0.0D0
                  EVFRAC_CD2_water(J) = 0.0D0
                  EVFRAC_CD2_bare(J) = 0.0D0
                  EVFRAC_CD3(J) = 0.0D0
               end if
               ! This test is probably not needed but in case, any reactions with K are set to non DESORPTION.
               if ((REACTION_COMPOUNDS_NAMES(1, J) (:1) == 'K          ') .and. &
                   ((REACTION_COMPOUNDS_NAMES(4, J) (:1) == 'K          '))) then
                  EVFRAC_CD1(J) = 1.0D0
                  EVFRAC_CD2_water(J) = 1.0D0
                  EVFRAC_CD2_bare(J) = 1.0D0
                  EVFRAC_CD3(J) = 1.0D0
               end if
               ! Special case for the reaction JH2 + JH2 -> JH2 + H2, which should be computed without chemical
               ! desorption (Hincelin et al.)
               if ((REACTION_COMPOUNDS_NAMES(1, J) == 'JH2        ') .and. &
                   (REACTION_COMPOUNDS_NAMES(2, J) == 'JH2        ') .and. &
                   (REACTION_COMPOUNDS_NAMES(4, J) == 'JH2        ') .and. &
                   (REACTION_COMPOUNDS_NAMES(5, J) == 'H2         ')) then
                  EVFRAC_CD1(J) = 1.0D0
                  EVFRAC_CD2_water(J) = 1.0D0
                  EVFRAC_CD2_bare(J) = 1.0D0
                  EVFRAC_CD3(J) = 1.0D0
               end if
            end if
            ! End of calculation of the desorption fraction. In ode_solver, the rate coefficients are multiplied
            ! by the correct value.

            ! ------ Calculate quantum activation energy
            REDMAS = SMASS(reactant_1_idx(J))*SMASS(reactant_2_idx(J))/(SMASS(reactant_1_idx(J)) + SMASS(reactant_2_idx(J)))
            SURF_REACT_PROBA(J) = 2.0d0*CHEMICAL_BARRIER_THICKNESS/H_BARRE*sqrt(2.0d0*AMU*REDMAS*K_B*RATE_C(J))
            SURF_REACT_PROBA_H(J) = 2.0d0*CHEMICAL_BARRIER_THICKNESS/H_BARRE*sqrt(2.0d0*AMU*K_B*RATE_C(J))
         end if

         ! === ITYPE 16 - C.R. DESORPTION
         if (REACTION_TYPE(J) == 16) then
            if (SMASS(reactant_1_idx(J)) == 0) branching_ratio(J) = 0.0d0
         end if

         ! === ITYPE 99 - ACCRETION
         if (REACTION_TYPE(J) == 99) then
            ! ------ Save tag of resultant grain surface species
            do I = 1, nb_species
               if (REACTION_COMPOUNDS_NAMES(4, J) == species_name(I)) reactant_2_idx(J) = I
            end do
         end if

      end do

      ! === Zero dummy H2 formation rxns, if necc.
      !      if (IS_GRAIN_REACTIONS.NE.0) then
      !         branching_ratio(1)=0.d0
      !         branching_ratio(2)=0.d0
      !      endif

      return
   end subroutine init_reaction_rates

end module nautilus_main
