module ode_solver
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
   !> @brief Initialize reactants and products of all reactions
   !
   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   subroutine set_chemical_reactants()
      use global_variables

      ! Locals
      integer :: I, J, L

      integer :: no_species

      no_species = nb_species + 1

      ! By default, non existing reactants (dummy species) will be assigned (nb_species+1)
      REACTION_COMPOUNDS_ID(1:MAX_COMPOUNDS, 1:nb_reactions) = no_species

      do I = 1, nb_reactions
         do J = 1, nb_species

            do L = 1, MAX_COMPOUNDS
               if (REACTION_COMPOUNDS_NAMES(L, I) == species_name(J)) then
                  REACTION_COMPOUNDS_ID(L, I) = J
               end if
            end do

         end do
      end do

      return
   end subroutine set_chemical_reactants

   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   !> @author
   !> Christophe Cossou
   !
   !> @date 2014
   !
   ! DESCRIPTION:
   !> @brief Count the number of non-zeros elements in each line of the jacobian
   !! to dimension the arrays used in ODEPACK.
   !
   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   subroutine count_nonzeros()
      use global_variables
      implicit none(type, external)

      ! Locals
      integer :: i

      ! Dummy parameters for restricted call of get_jacobian
      real(double_precision), dimension(nb_species) :: DUMMYPDJ, DUMMYY
      integer :: IDUMMY
      integer, parameter :: dummy_n = 3
      real(double_precision), parameter :: dummy_t = 0.0d0
      real(double_precision), dimension(dummy_n) :: dummy_ian, dummy_jan

      integer :: max_nonzeros, NUMBERJAC

      ! TODO comment not needed anymore maybe include it in the routine doxygen documentation
      ! Dimension of the work arrays for the solver
      ! The number of non zero values is checked with the testjac flag
      ! nb_nonzeros_values should be around the largest printed value

      ! Forced initialisation of global variables that will be needed, especially for the 'set_constant_rates' part. We donc care about specific values,
      !! all that counts is that we can retrieve the number of non-zeros elements.

      max_nonzeros = 0

      dummyy(1:nb_species) = 1.0d-5

      call set_constant_rates()
      call set_dependant_rates(dummyy)
      if (is_3_phase == 1) call set_dependant_rates_3phase(dummyy)

      do IDUMMY = 1, nb_species
         call get_jacobian(n=dummy_n, t=dummy_t, y=dummyy, j=idummy, ian=dummy_ian, jan=dummy_jan, pdj=dummypdj)

         NUMBERJAC = 0
         do i = 1, nb_species
            if (dummypdj(i) /= 0.0d0) then
               NUMBERJAC = NUMBERJAC + 1
            end if
         end do

         if (NUMBERJAC > max_nonzeros) then
            max_nonzeros = NUMBERJAC
         end if

      end do

      nb_nonzeros_values = max_nonzeros

      return
   end subroutine count_nonzeros

   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   !> @author
   !> Christophe Cossou & Franck Hersant
   !
   !> @date 2014
   !
   ! DESCRIPTION:
   !> @brief Computes a column (for the J-th species) of the chemical jacobian.
   !!\n Documentation from ODEPACK:\nuser-supplied subroutine defining the
   !!\n ODE system.  The system must be put in the first-order
   !!\n form dy/dt = f(t,y), where f is a vector-valued function
   !!\n of the scalar t and the vector y.  Subroutine F is to
   !!\n compute the function f.  It is to have the form
   !!\n      SUBROUTINE F (NEQ, T, Y, YDOT)
   !!\n      DOUBLE PRECISION T, Y(*), YDOT(*)
   !!\n where NEQ, T, and Y are input, and the array YDOT = f(t,y)
   !!\n is output.  Y and YDOT are arrays of length NEQ.
   !!\n Subroutine F should not alter y(1),...,y(NEQ).
   !!\n F must be declared External in the calling program.
   !!\n
   !!\n Subroutine F may access user-defined quantities in
   !!\n NEQ(2),... and/or in Y(NEQ(1)+1),... if NEQ is an array
   !!\n (dimensioned in F) and/or Y has length exceeding NEQ(1).
   !!\n See the descriptions of NEQ and Y below.
   !!\n
   !!\n If quantities computed in the F routine are needed
   !!\n externally to DLSODES, an extra call to F should be made
   !!\n for this purpose, for consistent and accurate results.
   !!\n If only the derivative dy/dt is needed, use DINTDY instead.
   !
   !> @warning Even if N, T, IAN, and JAN are not actually used, they are needed
   !! because ODEPACK need a routine with a specific format, and specific inputs
   !! and outputs
   !
   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   subroutine get_jacobian(N, T, Y, J, IAN, JAN, PDJ)
      use global_variables
      implicit none(type, external)

      ! Inputs
      integer, intent(in) :: N !<[in] number of first order ODEs.
      integer, intent(in) :: J !<[in] Index representing the J-th column of the jacobian
      real(double_precision), intent(in) :: T !<[in] the initial value of the independent variable t.
      real(double_precision), intent(in), dimension(N) :: IAN !<[in] structure descriptor array of size N + 1.
      real(double_precision), intent(in), dimension(N) :: JAN !<[in] structure descriptor array of size NNZ.
      !!\n IAN and JAN together describe the sparsity
      !!\n structure of the Jacobian matrix, as used by
      !!\n DLSODES when MITER = 1 or 2.
      !!\n JAN contains the row indices of the nonzero
      !!\n locations, reading in columnwise order, and
      !!\n IAN contains the starting locations in JAN of
      !!\n the descriptions of columns 1,...,NEQ, in
      !!\n that order, with IAN(1) = 1.  Thus for each
      !!\n j = 1,...,NEQ, the row indices i of the
      !!\n nonzero locations in column j are
      !!\n i = JAN(k),  IAN(j) .le. k .lt. IAN(j+1).
      !!\n Note that IAN(NEQ+1) = NNZ + 1.
      !!\n (If MOSS = 0, IAN/JAN may differ from the
      !!\n input IA/JA because of a different ordering
      !!\n in each column, and added diagonal entries.)
      real(double_precision), intent(in), dimension(nb_species) :: Y !< [in] abundances

      ! Outputs
      real(double_precision), intent(out), dimension(nb_species) :: PDJ !<[out] J-th column of df/dy

      ! Locals
      integer :: no_species

      real(double_precision), allocatable, dimension(:), save :: PDJ2
      integer :: i
      integer :: reactant1_idx, reactant2_idx, reactant3_idx, product1_idx, product2_idx, product3_idx, product4_idx, product5_idx
      integer :: reaction_idx ! The index of a given reaction

      ! Temp values to increase speed
      real(double_precision) :: H_number_density_squared ! H_number_density*H_number_density, to gain speed
      real(double_precision) :: tmp_value ! To optimize speed, temporary variable is created to avoid multiple calculation of the same thing

      no_species = nb_species + 1 ! Index corresponding to no species (meaning that there is no 3rd reactant for instance

      H_number_density_squared = actual_gas_density*actual_gas_density

      if (.not. allocated(PDJ2)) allocate (PDJ2(nb_species + 1))
      PDJ2 = 0.0d0

      do i = 1, nb_reactions_using_species(j)
         reaction_idx = relevant_reactions(i, j) ! j being the species index, given as a parameter
         if ((REACTION_TYPE(reaction_idx) /= 90)) then

            reactant1_idx = REACTION_COMPOUNDS_ID(1, reaction_idx)
            reactant2_idx = REACTION_COMPOUNDS_ID(2, reaction_idx)
            reactant3_idx = REACTION_COMPOUNDS_ID(3, reaction_idx)

            product1_idx = REACTION_COMPOUNDS_ID(4, reaction_idx)
            product2_idx = REACTION_COMPOUNDS_ID(5, reaction_idx)
            product3_idx = REACTION_COMPOUNDS_ID(6, reaction_idx)
            product4_idx = REACTION_COMPOUNDS_ID(7, reaction_idx)
            product5_idx = REACTION_COMPOUNDS_ID(8, reaction_idx)

            ! if statements are written in a specific order to increase speed. The goal is to test first the most probable event, and
            !! then always go to 'else' statement, not to test if we have already found our case. One, then two bodies reactions are the most
            !! abundants reactions.

            ! One reactant only
            if (reactant2_idx == no_species) then
               if (reactant1_idx == J) then
                  tmp_value = reaction_rates(reaction_idx)
                  PDJ2(product1_idx) = PDJ2(product1_idx) + tmp_value
                  PDJ2(product2_idx) = PDJ2(product2_idx) + tmp_value
                  PDJ2(product3_idx) = PDJ2(product3_idx) + tmp_value
                  PDJ2(product4_idx) = PDJ2(product4_idx) + tmp_value
                  PDJ2(product5_idx) = PDJ2(product5_idx) + tmp_value
                  PDJ2(reactant1_idx) = PDJ2(reactant1_idx) - tmp_value
               end if

               ! Two bodies reaction
            else if ((reactant3_idx == no_species)) then
               if ((reactant1_idx == J) .and. (REACTION_TYPE(reaction_idx) /= 90)) then
                  tmp_value = reaction_rates(reaction_idx)*Y(reactant2_idx)*actual_gas_density
                  PDJ2(product1_idx) = PDJ2(product1_idx) + tmp_value
                  PDJ2(product2_idx) = PDJ2(product2_idx) + tmp_value
                  PDJ2(product3_idx) = PDJ2(product3_idx) + tmp_value
                  PDJ2(product4_idx) = PDJ2(product4_idx) + tmp_value
                  PDJ2(product5_idx) = PDJ2(product5_idx) + tmp_value
                  PDJ2(reactant1_idx) = PDJ2(reactant1_idx) - tmp_value
                  PDJ2(reactant2_idx) = PDJ2(reactant2_idx) - tmp_value
               end if

               if ((reactant2_idx == J) .and. (REACTION_TYPE(reaction_idx) /= 90)) then
                  tmp_value = reaction_rates(reaction_idx)*Y(reactant1_idx)*actual_gas_density
                  PDJ2(product1_idx) = PDJ2(product1_idx) + tmp_value
                  PDJ2(product2_idx) = PDJ2(product2_idx) + tmp_value
                  PDJ2(product3_idx) = PDJ2(product3_idx) + tmp_value
                  PDJ2(product4_idx) = PDJ2(product4_idx) + tmp_value
                  PDJ2(product5_idx) = PDJ2(product5_idx) + tmp_value
                  PDJ2(reactant1_idx) = PDJ2(reactant1_idx) - tmp_value
                  PDJ2(reactant2_idx) = PDJ2(reactant2_idx) - tmp_value
               end if

               ! Three bodies reaction
            else
               if (reactant1_idx == J) then
                  tmp_value = reaction_rates(reaction_idx)*Y(reactant2_idx)*Y(reactant3_idx)*H_number_density_squared
                  PDJ2(product1_idx) = PDJ2(product1_idx) + tmp_value
                  PDJ2(product2_idx) = PDJ2(product2_idx) + tmp_value
                  PDJ2(product3_idx) = PDJ2(product3_idx) + tmp_value
                  PDJ2(product4_idx) = PDJ2(product4_idx) + tmp_value
                  PDJ2(product5_idx) = PDJ2(product5_idx) + tmp_value
                  PDJ2(reactant1_idx) = PDJ2(reactant1_idx) - tmp_value
                  PDJ2(reactant2_idx) = PDJ2(reactant2_idx) - tmp_value
                  PDJ2(reactant3_idx) = PDJ2(reactant3_idx) - tmp_value
               end if

               if (reactant2_idx == J) then
                  tmp_value = reaction_rates(reaction_idx)*Y(reactant1_idx)*Y(reactant3_idx)*H_number_density_squared
                  PDJ2(product1_idx) = PDJ2(product1_idx) + tmp_value
                  PDJ2(product2_idx) = PDJ2(product2_idx) + tmp_value
                  PDJ2(product3_idx) = PDJ2(product3_idx) + tmp_value
                  PDJ2(product4_idx) = PDJ2(product4_idx) + tmp_value
                  PDJ2(product5_idx) = PDJ2(product5_idx) + tmp_value
                  PDJ2(reactant1_idx) = PDJ2(reactant1_idx) - tmp_value
                  PDJ2(reactant2_idx) = PDJ2(reactant2_idx) - tmp_value
                  PDJ2(reactant3_idx) = PDJ2(reactant3_idx) - tmp_value
               end if

               if (reactant3_idx == J) then
                  tmp_value = reaction_rates(reaction_idx)*Y(reactant1_idx)*Y(reactant2_idx)*H_number_density_squared
                  PDJ2(product1_idx) = PDJ2(product1_idx) + tmp_value
                  PDJ2(product2_idx) = PDJ2(product2_idx) + tmp_value
                  PDJ2(product3_idx) = PDJ2(product3_idx) + tmp_value
                  PDJ2(product4_idx) = PDJ2(product4_idx) + tmp_value
                  PDJ2(product5_idx) = PDJ2(product5_idx) + tmp_value
                  PDJ2(reactant1_idx) = PDJ2(reactant1_idx) - tmp_value
                  PDJ2(reactant2_idx) = PDJ2(reactant2_idx) - tmp_value
                  PDJ2(reactant3_idx) = PDJ2(reactant3_idx) - tmp_value
               end if
            end if
         end if

      end do

      if ((type_id_start(90) /= 0) .and. (is_nondiffusive_chem == 1)) then
         do i = type_id_start(90), type_id_stop(90)
            reaction_idx = I

            ! do i = 1, nb_reactions_using_species(j)
            !reaction_idx = relevant_reactions(i, j) ! j being the species index, given as a parameter
            !if ((REACTION_TYPE(reaction_idx) == 90).and.(is_nondiffusive_chem == 1)) then
            ! write(*,*) species_name(J),REACTION_COMPOUNDS_NAMES(:,reaction_idx),REACTION_TYPE(reaction_idx)

            ! Special treatment for the non-diffusive chemistry as the rates are not a typical multiplication but a
            ! sum and that both terms can be dependent on the reactants and products abundances.
            !write(*,*) reaction_compounds_names(:,reaction_idx)
            reactant1_idx = REACTION_COMPOUNDS_ID(1, reaction_idx)
            reactant2_idx = REACTION_COMPOUNDS_ID(2, reaction_idx)
            reactant3_idx = REACTION_COMPOUNDS_ID(3, reaction_idx)

            product1_idx = REACTION_COMPOUNDS_ID(4, reaction_idx)
            product2_idx = REACTION_COMPOUNDS_ID(5, reaction_idx)
            product3_idx = REACTION_COMPOUNDS_ID(6, reaction_idx)
            product4_idx = REACTION_COMPOUNDS_ID(7, reaction_idx)
            product5_idx = REACTION_COMPOUNDS_ID(8, reaction_idx)

            tmp_value = 0.0D0
            if ((reactant1_idx == J) .and. (RATE_APP(reactant2_idx) /= 0.0D0)) then

               tmp_value = (BARR_nodiff(reaction_idx)*(1.0D0/RATE_APP(reactant2_idx) + tAB_nodiff(reaction_idx)) + &
                            BARR_nodiff(reaction_idx)*Y(reactant1_idx)*(RATE_APP_prop(2, 1, reaction_idx)/RATE_APP(reactant2_idx)**2.0D0))/ &
                           ((1.0D0/RATE_APP(reactant2_idx) + tAB_nodiff(reaction_idx))**2.0D0)
               !                           write(*,*) species_name(J),REACTION_COMPOUNDS_NAMES(:,reaction_idx),REACTION_TYPE(reaction_idx)
               !                           write(*,*) tmp_value, BARR_nodiff(reaction_idx), RATE_APP(reactant2_idx), &
               !                           tAB_nodiff(reaction_idx), Y(reactant1_idx), RATE_APP_prop(2, 1, reaction_idx)

               PDJ2(product1_idx) = PDJ2(product1_idx) + tmp_value
               PDJ2(product2_idx) = PDJ2(product2_idx) + tmp_value
               PDJ2(product3_idx) = PDJ2(product3_idx) + tmp_value
               PDJ2(product4_idx) = PDJ2(product4_idx) + tmp_value
               PDJ2(product5_idx) = PDJ2(product5_idx) + tmp_value
               PDJ2(reactant1_idx) = PDJ2(reactant1_idx) - tmp_value
               PDJ2(reactant2_idx) = PDJ2(reactant2_idx) - tmp_value
            end if
            tmp_value = 0.0D0
            if ((reactant2_idx == J) .and. RATE_APP(reactant1_idx) /= 0.0D0) then
               tmp_value = (BARR_nodiff(reaction_idx)*(1.0D0/RATE_APP(reactant1_idx) + tAB_nodiff(reaction_idx)) + &
                            BARR_nodiff(reaction_idx)*Y(reactant2_idx)*(RATE_APP_prop(1, 2, reaction_idx)/RATE_APP(reactant1_idx)**2.0D0))/ &
                           ((1.0D0/RATE_APP(reactant1_idx) + tAB_nodiff(reaction_idx))**2.0D0)
               !write(*,*) species_name(J),REACTION_COMPOUNDS_NAMES(:,reaction_idx),REACTION_TYPE(reaction_idx)
               !write(*,*) tmp_value, BARR_nodiff(reaction_idx), RATE_APP(reactant2_idx), &
               !tAB_nodiff(reaction_idx), Y(reactant1_idx), RATE_APP_prop(2, 1, reaction_idx)

               PDJ2(product1_idx) = PDJ2(product1_idx) + tmp_value
               PDJ2(product2_idx) = PDJ2(product2_idx) + tmp_value
               PDJ2(product3_idx) = PDJ2(product3_idx) + tmp_value
               PDJ2(product4_idx) = PDJ2(product4_idx) + tmp_value
               PDJ2(product5_idx) = PDJ2(product5_idx) + tmp_value
               PDJ2(reactant1_idx) = PDJ2(reactant1_idx) - tmp_value
               PDJ2(reactant2_idx) = PDJ2(reactant2_idx) - tmp_value
            end if
            tmp_value = 0.0D0
            if ((product1_idx == J) .and. (RATE_APP(reactant2_idx) /= 0.0D0) .and. (RATE_APP(reactant1_idx) /= 0.0D0)) then
               tmp_value = (BARR_nodiff(reaction_idx)*Y(reactant1_idx)* &
                            RATE_APP_prop(2, 3, reaction_idx)/(RATE_APP(reactant2_idx)**2.0D0* &
                                                               (1.0D0/RATE_APP(reactant2_idx) + tAB_nodiff(reaction_idx))**2.0D0)) + &
                           (BARR_nodiff(reaction_idx)*Y(reactant2_idx)*RATE_APP_prop(1, 3, reaction_idx)/ &
                            (RATE_APP(reactant1_idx)**2.0D0*(1.0D0/RATE_APP(reactant1_idx) + tAB_nodiff(reaction_idx))**2.0D0))
               !write(*,*) species_name(J),REACTION_COMPOUNDS_NAMES(:,reaction_idx),REACTION_TYPE(reaction_idx)
               !write(*,*) tmp_value, BARR_nodiff(reaction_idx), RATE_APP(reactant2_idx), &
               !tAB_nodiff(reaction_idx), Y(reactant1_idx), RATE_APP_prop(2, 3, reaction_idx),RATE_APP_prop(1, 3, reaction_idx)

               PDJ2(product1_idx) = PDJ2(product1_idx) + tmp_value
               PDJ2(product2_idx) = PDJ2(product2_idx) + tmp_value
               PDJ2(product3_idx) = PDJ2(product3_idx) + tmp_value
               PDJ2(product4_idx) = PDJ2(product4_idx) + tmp_value
               PDJ2(product5_idx) = PDJ2(product5_idx) + tmp_value
               PDJ2(reactant1_idx) = PDJ2(reactant1_idx) - tmp_value
               PDJ2(reactant2_idx) = PDJ2(reactant2_idx) - tmp_value
            end if
            tmp_value = 0.0D0
            if ((product2_idx == J) .and. (RATE_APP(reactant2_idx) /= 0.0D0) .and. (RATE_APP(reactant1_idx) /= 0.0D0)) then
               tmp_value = (BARR_nodiff(reaction_idx)*Y(reactant1_idx)*RATE_APP_prop(2, 4, reaction_idx)/ &
                            (RATE_APP(reactant2_idx)**2.0D0*(1.0D0/RATE_APP(reactant2_idx) + tAB_nodiff(reaction_idx))**2.0D0)) &
                           + (BARR_nodiff(reaction_idx)*Y(reactant2_idx)*RATE_APP_prop(1, 4, reaction_idx)/ &
                              (RATE_APP(reactant1_idx)**2.0D0*(1.0D0/RATE_APP(reactant1_idx) + tAB_nodiff(reaction_idx))**2.0D0))
               PDJ2(product1_idx) = PDJ2(product1_idx) + tmp_value
               PDJ2(product2_idx) = PDJ2(product2_idx) + tmp_value
               PDJ2(product3_idx) = PDJ2(product3_idx) + tmp_value
               PDJ2(product4_idx) = PDJ2(product4_idx) + tmp_value
               PDJ2(product5_idx) = PDJ2(product5_idx) + tmp_value
               PDJ2(reactant1_idx) = PDJ2(reactant1_idx) - tmp_value
               PDJ2(reactant2_idx) = PDJ2(reactant2_idx) - tmp_value
            end if
            tmp_value = 0.0D0
            if ((product3_idx == J) .and. (RATE_APP(reactant2_idx) /= 0.0D0) .and. (RATE_APP(reactant1_idx) /= 0.0D0)) then
               tmp_value = (BARR_nodiff(reaction_idx)*Y(reactant1_idx)*RATE_APP_prop(2, 5, reaction_idx)/ &
                            (RATE_APP(reactant2_idx)**2.0D0*(1.0D0/RATE_APP(reactant2_idx) + tAB_nodiff(reaction_idx))**2.0D0)) &
                           + (BARR_nodiff(reaction_idx)*Y(reactant2_idx)*RATE_APP_prop(1, 5, reaction_idx)/ &
                              (RATE_APP(reactant1_idx)**2.0D0*(1.0D0/RATE_APP(reactant1_idx) + tAB_nodiff(reaction_idx))**2.0D0))
               PDJ2(product1_idx) = PDJ2(product1_idx) + tmp_value
               PDJ2(product2_idx) = PDJ2(product2_idx) + tmp_value
               PDJ2(product3_idx) = PDJ2(product3_idx) + tmp_value
               PDJ2(product4_idx) = PDJ2(product4_idx) + tmp_value
               PDJ2(product5_idx) = PDJ2(product5_idx) + tmp_value
               PDJ2(reactant1_idx) = PDJ2(reactant1_idx) - tmp_value
               PDJ2(reactant2_idx) = PDJ2(reactant2_idx) - tmp_value
            end if
            tmp_value = 0.0D0
            if ((product4_idx == J) .and. (RATE_APP(reactant2_idx) /= 0.0D0) .and. (RATE_APP(reactant1_idx) /= 0.0D0)) then
               tmp_value = (BARR_nodiff(reaction_idx)*Y(reactant1_idx)*RATE_APP_prop(2, 6, reaction_idx) &
                            /(RATE_APP(reactant2_idx)**2.0D0*(1.0D0/RATE_APP(reactant2_idx) + &
                                                              tAB_nodiff(reaction_idx))**2.0D0)) + (BARR_nodiff(reaction_idx)*Y(reactant2_idx)* &
                                                                                                    RATE_APP_prop(1, 6, reaction_idx)/(RATE_APP(reactant1_idx)**2.0D0*(1.0D0/RATE_APP(reactant1_idx) &
                                                                                                                                                                       + tAB_nodiff(reaction_idx))**2.0D0))

               PDJ2(product1_idx) = PDJ2(product1_idx) + tmp_value
               PDJ2(product2_idx) = PDJ2(product2_idx) + tmp_value
               PDJ2(product3_idx) = PDJ2(product3_idx) + tmp_value
               PDJ2(product4_idx) = PDJ2(product4_idx) + tmp_value
               PDJ2(product5_idx) = PDJ2(product5_idx) + tmp_value
               PDJ2(reactant1_idx) = PDJ2(reactant1_idx) - tmp_value
               PDJ2(reactant2_idx) = PDJ2(reactant2_idx) - tmp_value
            end if
            tmp_value = 0.0D0
            if ((product5_idx == J) .and. (RATE_APP(reactant2_idx) /= 0.0D0) .and. (RATE_APP(reactant1_idx) /= 0.0D0)) then
               tmp_value = (BARR_nodiff(reaction_idx)*Y(reactant1_idx)*RATE_APP_prop(2, 7, reaction_idx)/ &
                            (RATE_APP(reactant2_idx)**2.0D0*(1.0D0/RATE_APP(reactant2_idx) + tAB_nodiff(reaction_idx))**2.0D0)) &
                           + (BARR_nodiff(reaction_idx)*Y(reactant2_idx)*RATE_APP_prop(1, 7, reaction_idx)/ &
                              (RATE_APP(reactant1_idx)**2.0D0*(1.0D0/RATE_APP(reactant1_idx) + tAB_nodiff(reaction_idx))**2.0D0))
               PDJ2(product1_idx) = PDJ2(product1_idx) + tmp_value
               PDJ2(product2_idx) = PDJ2(product2_idx) + tmp_value
               PDJ2(product3_idx) = PDJ2(product3_idx) + tmp_value
               PDJ2(product4_idx) = PDJ2(product4_idx) + tmp_value
               PDJ2(product5_idx) = PDJ2(product5_idx) + tmp_value
               PDJ2(reactant1_idx) = PDJ2(reactant1_idx) - tmp_value
               PDJ2(reactant2_idx) = PDJ2(reactant2_idx) - tmp_value
            end if
            !end if
         end do
      end if

      !do i = 1, nb_species
      !    write(*,*) species_name(I),PDJ2(i)
      !end do

      PDJ(1:nb_species) = PDJ2(1:nb_species)

      !write(*,*) PDJ(indJH)

      return
   end subroutine get_jacobian

   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   !> @author
   !> Christophe Cossou
   !
   !> @date 2014
   !
   ! DESCRIPTION:
   !> @brief Read the full list of reactions and retrieve, for each species
   !! the list of reactions involving it. This will be used in get_jacobian
   !! to increase speed.
   !!\n\n
   !! max_reactions_same_species is set here. nb_reactions_using_species and relevant_reactions array are set here.
   !
   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   subroutine init_relevant_reactions()
      use global_variables

      ! Locals
      integer, dimension(nb_reactions, nb_species + 1) :: is_species_used ! For each species, tell which reactions use it or not
      !! (0 if not used, 1 if used at least once)

      integer :: reaction, species, idx
      integer :: reactant1_idx, reactant2_idx, reactant3_idx

      is_species_used(1:nb_reactions, 1:nb_species + 1) = 0

      do reaction = 1, nb_reactions

         reactant1_idx = REACTION_COMPOUNDS_ID(1, reaction)
         reactant2_idx = REACTION_COMPOUNDS_ID(2, reaction)
         reactant3_idx = REACTION_COMPOUNDS_ID(3, reaction)

         is_species_used(reaction, reactant1_idx) = 1
         is_species_used(reaction, reactant2_idx) = 1
         is_species_used(reaction, reactant3_idx) = 1

      end do

      ! We get the total number of reactions in which each species can be involved
      ! We skip the 'nb_species+1' species that is only a fake species for "no reactant"
      nb_reactions_using_species(1:nb_species) = sum(is_species_used(1:nb_reactions, 1:nb_species), 1)

      ! What is the maximum number of reactions involving one particular species?
      max_reactions_same_species = maxval(nb_reactions_using_species(1:nb_species))

      allocate (relevant_reactions(max_reactions_same_species, nb_species))

      relevant_reactions(1:max_reactions_same_species, 1:nb_species) = 0 ! For the extra elements (because not all species
      !! will have 'max_reactions' reactions involving it).

      ! For each species, we get the references of reactions that have it as a reactant. The number of reactions is different for each species
      !! Thus, at least one species will have a full line of meaningful indexes. The other will have the rest of their line completed by zeros.
      do species = 1, nb_species
         idx = 1
         do reaction = 1, nb_reactions
            if (is_species_used(reaction, species) == 1) then
               relevant_reactions(idx, species) = reaction
               idx = idx + 1
            end if
         end do
      end do

      return
   end subroutine init_relevant_reactions

   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   !> @author
   !> Christophe Cossou
   !
   !> @date 2014
   !
   ! DESCRIPTION:
   !> @brief Initialize working arrays used for ODEPACK. We must know
   !! in advance the maximum number of non-zeros elements.
   !
   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   subroutine initialize_work_arrays()
      use global_variables

      lrw = 20 + 3*nb_nonzeros_values*nb_species + 21*nb_species
      liw = 31 + 3*nb_nonzeros_values*nb_species + 21*nb_species

      allocate (iwork(liw))
      allocate (rwork(lrw))

      iwork(1:liw) = 0
      rwork(1:lrw) = 0.0d0

      return
   end subroutine initialize_work_arrays

   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   !> @author
   !> Franck Hersant
   !
   !> @date 2008
   !
   ! DESCRIPTION:
   !> @brief Calculates the position of non-zero values in the jacobian.
   !! Set the global variables iwork and rwork
   !
   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   subroutine set_work_arrays(Y)
      use global_variables

      ! Inputs
      real(double_precision), intent(in), dimension(nb_species) :: Y !< [in] abundances

      ! Locals
      integer :: i, j, k
      real(double_precision), allocatable, dimension(:), save :: PDJ
      integer :: NNZ

      ! Dummy parameters for restricted call of get_jacobian
      integer, parameter :: dummy_n = 3
      real(double_precision), parameter :: dummy_t = 0.0d0
      real(double_precision), dimension(dummy_n) :: dummy_ian, dummy_jan

      ! For IA and JA
      integer, dimension(nb_species + 1) :: IA !< For each species, the number (minus 1) of non-zeros values for the previous species
      integer, dimension(liw) :: JA !< List the non-zeros values. For each non-zeros values, tell to what species it correspond

      if (.not. allocated(PDJ)) allocate (PDJ(nb_species))
      PDJ = 0.0d0

      call set_constant_rates()
      call set_dependant_rates(Y)
      if (is_3_phase == 1) call set_dependant_rates_3phase(Y)

      ! Initialize work arrays

      iwork(1:liw) = 0
      rwork(1:lrw) = 0.0d0
      IWORK(5) = 5
      RWORK(6) = 3.154D14
      IWORK(6) = 10000
      IWORK(7) = 2

      if (.not. (first_step_done)) then
         IWORK(6) = 2000
      end if

      k = 1

      do j = 1, nb_species
         call get_jacobian(n=dummy_n, t=dummy_t, y=Y, j=J, ian=dummy_ian, jan=dummy_jan, pdj=PDJ)

         IA(j) = k

         do i = 1, nb_species
            if (abs(PDJ(i)) > 1.0d-99) then
               JA(k) = i
               k = k + 1
            end if
         end do

      end do

      IA(nb_species + 1) = k

      NNZ = IA(nb_species + 1) - 1
      iwork(30 + 1:30 + nb_species + 1) = IA(1:nb_species + 1)
      iwork(31 + nb_species + 1:31 + nb_species + NNZ) = JA(1:NNZ)

      return
   end subroutine set_work_arrays

   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   !> @author
   !> Franck Hersant
   !
   !> @date 2008
   !
   ! DESCRIPTION:
   !> @brief Computes the chemical evolution. In particular, calculate all the
   !! derivatives for abundances.
   !
   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   subroutine get_temporal_derivatives(N, T, Y, YDOT)
      use global_variables

      ! Inputs
      integer, intent(in) :: N !<[in] number of first order ODEs.
      real(double_precision), intent(in), dimension(nb_species) :: Y !< [in] abundances
      real(double_precision), intent(in) :: T !<[in] Not used by the code, but needed for the ODEPACK call format expected for FCHEM in dlsodes

      ! Outputs
      real(double_precision), intent(out), dimension(nb_species) :: YDOT !<[out] derivative of the abundances

      ! Locals
      integer :: no_species
      real(double_precision), allocatable, dimension(:), save :: YD2
      real(double_precision), allocatable, dimension(:), save :: YDTMP1, YDTMP2
      integer :: I, j
      integer :: reactant1_idx, reactant2_idx, reactant3_idx, product1_idx, &
                 product2_idx, product3_idx, product4_idx, product5_idx
      integer :: reactant1_idx2, reactant2_idx2, reactant3_idx2, product1_idx2, &
                 product2_idx2, product3_idx2, product4_idx2, product5_idx2

      real(double_precision) :: rate

      if (.not. allocated(YD2)) allocate (YD2(nb_species + 1))
      YD2 = 0.0d0
      if (.not. allocated(YDTMP1)) allocate (YDTMP1(nb_species + 1))
      YDTMP1 = 0.0d0
      if (.not. allocated(YDTMP2)) allocate (YDTMP2(nb_species + 1))
      YDTMP2 = 0.0d0

      call set_dependant_rates(y)

      no_species = nb_species + 1

      ydot(1:nb_species) = 0.0d0

      ! Addition for non-diffusive chemistry / March 2025 VW
      RATE_APP_prop(:, :, :) = 0.0d0
      RATE_APP(:) = 0.0d0
      Rcomp_1(:) = 0.0D0
      Rcomp_2(:) = 0.0D0

      ! The differential equations are calculated in a loop here
      do I = 1, nb_reactions

         reactant1_idx = REACTION_COMPOUNDS_ID(1, i)
         reactant2_idx = REACTION_COMPOUNDS_ID(2, i)
         reactant3_idx = REACTION_COMPOUNDS_ID(3, i)

         product1_idx = REACTION_COMPOUNDS_ID(4, i)
         product2_idx = REACTION_COMPOUNDS_ID(5, i)
         product3_idx = REACTION_COMPOUNDS_ID(6, i)
         product4_idx = REACTION_COMPOUNDS_ID(7, i)
         product5_idx = REACTION_COMPOUNDS_ID(8, i)

         ! Reaction type 90 is the non-diffusive surface chemistry computed differently from the classic diffusive one
         if (REACTION_TYPE(i) /= 90) then
            ! One reactant only
            if (reactant2_idx == no_species) then
               RATE = reaction_rates(I)*Y(reactant1_idx)
            else
               if (reactant3_idx == no_species) then
                  ! Two bodies reactions
                  RATE = reaction_rates(I)*Y(reactant1_idx)*Y(reactant2_idx)*actual_gas_density
               else
                  ! Three bodies reactions
                  RATE = reaction_rates(I)*Y(reactant1_idx)*Y(reactant2_idx)*Y(reactant3_idx)*actual_gas_density*actual_gas_density
               end if
            end if
         end if

         ! Used to compute the net rate of change in the total surface material
         if ((REACTION_TYPE(i) /= 40) .and. (REACTION_TYPE(i) /= 41) .and. (REACTION_TYPE(i) /= 90)) then

            ! We store the rate of appearance for each species computed from all types of reactions except 40, 41 and 90
            RATE_APP(product1_idx) = RATE_APP(product1_idx) + RATE
            if (product2_idx /= no_species) RATE_APP(product2_idx) = RATE_APP(product2_idx) + RATE
            if (product3_idx /= no_species) RATE_APP(product3_idx) = RATE_APP(product3_idx) + RATE
            if (product4_idx /= no_species) RATE_APP(product4_idx) = RATE_APP(product4_idx) + RATE
            if (product5_idx /= no_species) RATE_APP(product5_idx) = RATE_APP(product5_idx) + RATE

            YD2(product1_idx) = YD2(product1_idx) + RATE
            if (product2_idx /= no_species) YD2(product2_idx) = YD2(product2_idx) + RATE
            if (product3_idx /= no_species) YD2(product3_idx) = YD2(product3_idx) + RATE
            if (product4_idx /= no_species) YD2(product4_idx) = YD2(product4_idx) + RATE
            if (product5_idx /= no_species) YD2(product5_idx) = YD2(product5_idx) + RATE

            YD2(reactant1_idx) = YD2(reactant1_idx) - RATE
            if (reactant2_idx /= no_species) YD2(reactant2_idx) = YD2(reactant2_idx) - RATE
            if (reactant3_idx /= no_species) YD2(reactant3_idx) = YD2(reactant3_idx) - RATE

            YDTMP1(product1_idx) = YDTMP1(product1_idx) + RATE
            if (product2_idx /= no_species) YDTMP1(product2_idx) = YDTMP1(product2_idx) + RATE
            if (product3_idx /= no_species) YDTMP1(product3_idx) = YDTMP1(product3_idx) + RATE
            if (product4_idx /= no_species) YDTMP1(product4_idx) = YDTMP1(product4_idx) + RATE
            if (product5_idx /= no_species) YDTMP1(product5_idx) = YDTMP1(product5_idx) + RATE

            YDTMP2(reactant1_idx) = YDTMP2(reactant1_idx) - RATE
            if (reactant2_idx /= no_species) YDTMP2(reactant2_idx) = YDTMP2(reactant2_idx) - RATE
            if (reactant3_idx /= no_species) YDTMP2(reactant3_idx) = YDTMP2(reactant3_idx) - RATE

         end if

      end do

      if (is_3_phase == 1) then
         ! Compute the net rate of change in the total surface material
         rate_tot_acc = 0.0D+00
         rate_tot_des = 0.0D+00
         do i = nb_gaseous_species + 1, nb_species
            if ((species_name(i) (1:1) /= 'K') .and. (species_name(i) (1:1) /= 'J')) then
               print *, "Problem in the computation of rate_tot in get_temporal_derivatives..."
               stop
            end if
            if ((species_name(i) (1:1) == 'J')) then
               rate_tot_acc = rate_tot_acc + YDTMP1(i)
               rate_tot_des = rate_tot_des + YDTMP2(i)
            end if
         end do

         rate_tot = rate_tot_acc + rate_tot_des

         call set_dependant_rates_3phase(Y)

         do i = type_id_start(40), type_id_stop(40)
            reactant1_idx = REACTION_COMPOUNDS_ID(1, i)
            reactant2_idx = REACTION_COMPOUNDS_ID(2, i)
            reactant3_idx = REACTION_COMPOUNDS_ID(3, i)

            product1_idx = REACTION_COMPOUNDS_ID(4, i)
            product2_idx = REACTION_COMPOUNDS_ID(5, i)
            product3_idx = REACTION_COMPOUNDS_ID(6, i)
            product4_idx = REACTION_COMPOUNDS_ID(7, i)
            product5_idx = REACTION_COMPOUNDS_ID(8, i)

            RATE = reaction_rates(I)*Y(reactant1_idx)

            RATE_APP(product1_idx) = RATE_APP(product1_idx) + RATE
            if (product2_idx /= no_species) RATE_APP(product2_idx) = RATE_APP(product2_idx) + RATE
            if (product3_idx /= no_species) RATE_APP(product3_idx) = RATE_APP(product3_idx) + RATE
            if (product4_idx /= no_species) RATE_APP(product4_idx) = RATE_APP(product4_idx) + RATE
            if (product5_idx /= no_species) RATE_APP(product5_idx) = RATE_APP(product5_idx) + RATE

            YD2(product1_idx) = YD2(product1_idx) + RATE
            if (product2_idx /= no_species) YD2(product2_idx) = YD2(product2_idx) + RATE
            if (product3_idx /= no_species) YD2(product3_idx) = YD2(product3_idx) + RATE
            if (product4_idx /= no_species) YD2(product4_idx) = YD2(product4_idx) + RATE
            if (product5_idx /= no_species) YD2(product5_idx) = YD2(product5_idx) + RATE

            YD2(reactant1_idx) = YD2(reactant1_idx) - RATE
            if (reactant2_idx /= no_species) YD2(reactant2_idx) = YD2(reactant2_idx) - RATE
            if (reactant3_idx /= no_species) YD2(reactant3_idx) = YD2(reactant3_idx) - RATE

         end do

         do i = type_id_start(41), type_id_stop(41)
            reactant1_idx = REACTION_COMPOUNDS_ID(1, i)
            reactant2_idx = REACTION_COMPOUNDS_ID(2, i)
            reactant3_idx = REACTION_COMPOUNDS_ID(3, i)

            product1_idx = REACTION_COMPOUNDS_ID(4, i)
            if (product2_idx /= no_species) product2_idx = REACTION_COMPOUNDS_ID(5, i)
            if (product3_idx /= no_species) product3_idx = REACTION_COMPOUNDS_ID(6, i)
            if (product4_idx /= no_species) product4_idx = REACTION_COMPOUNDS_ID(7, i)
            if (product5_idx /= no_species) product5_idx = REACTION_COMPOUNDS_ID(8, i)

            RATE = reaction_rates(I)*Y(reactant1_idx)

            RATE_APP(product1_idx) = RATE_APP(product1_idx) + RATE
            if (product2_idx /= no_species) RATE_APP(product2_idx) = RATE_APP(product2_idx) + RATE
            if (product3_idx /= no_species) RATE_APP(product3_idx) = RATE_APP(product3_idx) + RATE
            if (product4_idx /= no_species) RATE_APP(product4_idx) = RATE_APP(product4_idx) + RATE
            if (product5_idx /= no_species) RATE_APP(product5_idx) = RATE_APP(product5_idx) + RATE

            YD2(product1_idx) = YD2(product1_idx) + RATE
            if (product2_idx /= no_species) YD2(product2_idx) = YD2(product2_idx) + RATE
            if (product3_idx /= no_species) YD2(product3_idx) = YD2(product3_idx) + RATE
            if (product4_idx /= no_species) YD2(product4_idx) = YD2(product4_idx) + RATE
            if (product5_idx /= no_species) YD2(product5_idx) = YD2(product5_idx) + RATE

            YD2(reactant1_idx) = YD2(reactant1_idx) - RATE
            if (reactant2_idx /= no_species) YD2(reactant2_idx) = YD2(reactant2_idx) - RATE
            if (reactant3_idx /= no_species) YD2(reactant3_idx) = YD2(reactant3_idx) - RATE

         end do
      end if

      ! Special treatment for the non-diffusive chemistry
      if ((type_id_start(90) /= 0) .and. (is_nondiffusive_chem == 1)) then
         do i = type_id_start(90), type_id_stop(90)

            reactant1_idx = REACTION_COMPOUNDS_ID(1, i)
            reactant2_idx = REACTION_COMPOUNDS_ID(2, i)
            reactant3_idx = REACTION_COMPOUNDS_ID(3, i)

            product1_idx = REACTION_COMPOUNDS_ID(4, i)
            product2_idx = REACTION_COMPOUNDS_ID(5, i)
            product3_idx = REACTION_COMPOUNDS_ID(6, i)
            product4_idx = REACTION_COMPOUNDS_ID(7, i)
            product5_idx = REACTION_COMPOUNDS_ID(8, i)

            if (reactant1_idx == no_species) stop '`reactant1_idx` is oob'
            if (reactant2_idx == no_species) stop '`reactant2_idx` is oob'
            if (product1_idx == no_species) stop '`product1_idx` is oob'

            Rcomp_1(I) = BARR_nodiff(I)/(1.0D0/RATE_APP(reactant2_idx) + tAB_nodiff(I))
            Rcomp_2(I) = BARR_nodiff(I)/(1.0D0/RATE_APP(reactant1_idx) + tAB_nodiff(I))

            RATE = (Rcomp_1(I)*Y(reactant1_idx) + Rcomp_2(I)*Y(reactant2_idx))

            !if ((RATE_APP(reactant2_idx) == 0.D0).OR.(RATE_APP(reactant1_idx) == 0.D0))  &
            !if (RATE == 0) &
            !if (t.gt.1e6*YEAR) &
            !write(*,*) REACTION_COMPOUNDS_NAMES(1,i),REACTION_COMPOUNDS_NAMES(2,i), REACTION_COMPOUNDS_NAMES(4,i), &
            !REACTION_COMPOUNDS_NAMES(5,i), REACTION_COMPOUNDS_NAMES(6,i), Rcomp_1(i), Rcomp_2(I)
            !if (is_nondiffusive_chem == 0) RATE = 0.D0

            YD2(product1_idx) = YD2(product1_idx) + RATE
            if (product2_idx /= no_species) YD2(product2_idx) = YD2(product2_idx) + RATE
            if (product3_idx /= no_species) YD2(product3_idx) = YD2(product3_idx) + RATE
            if (product4_idx /= no_species) YD2(product4_idx) = YD2(product4_idx) + RATE
            if (product5_idx /= no_species) YD2(product5_idx) = YD2(product5_idx) + RATE

            YD2(reactant1_idx) = YD2(reactant1_idx) - RATE
            if (reactant2_idx /= no_species) YD2(reactant2_idx) = YD2(reactant2_idx) - RATE
            if (reactant3_idx /= no_species) YD2(reactant3_idx) = YD2(reactant3_idx) - RATE

            ! After computing the rates, we have to compute the parts of the appearance rates of that depend on the species
            ! abundances involved in the reaction

            do J = 1, nb_reactions
               ! We excude the non-diffusive reactions
               if (REACTION_TYPE(J) == 90) cycle

               reactant1_idx2 = REACTION_COMPOUNDS_ID(1, j)
               reactant2_idx2 = REACTION_COMPOUNDS_ID(2, j)
               reactant3_idx2 = REACTION_COMPOUNDS_ID(3, j)

               product1_idx2 = REACTION_COMPOUNDS_ID(4, j)
               product2_idx2 = REACTION_COMPOUNDS_ID(5, j)
               product3_idx2 = REACTION_COMPOUNDS_ID(6, j)
               product4_idx2 = REACTION_COMPOUNDS_ID(7, j)
               product5_idx2 = REACTION_COMPOUNDS_ID(8, j)

               if (any(REACTION_COMPOUNDS_ID(4:8, J) == reactant1_idx)) then
                  ! Then we look at the reactions producing reactant1 in which the reactant2
                  ! is a reactant and are unimolecular reactions
                  if (any(REACTION_COMPOUNDS_ID(1:3, J) == reactant2_idx)) then
                     if (reactant2_idx2 == no_species) then
                        !we then compute the rate of appearance of reactant1 removing the abundance of reactant2
                        RATE_APP_prop(1, 2, I) = RATE_APP_prop(1, 2, I) + reaction_rates(J)
                     else
                        ! For bimolecular reactions
                        RATE_APP_prop(1, 2, I) = RATE_APP_prop(1, 2, I) + reaction_rates(J)*Y(reactant1_idx2)*Y(reactant2_idx2)* &
                                                 actual_gas_density/Y(reactant2_idx)
                     end if
                  end if
                  if (any(REACTION_COMPOUNDS_ID(1:3, J) == product1_idx)) then
                     ! Then we look at the reactions producing reactant1 in which product1 is a reactant
                     if (reactant2_idx2 == no_species) then
                        !we then compute the rate of appearance of reactant1 removing the abundance of product1
                        RATE_APP_prop(1, 3, I) = RATE_APP_prop(1, 3, I) + reaction_rates(J)
                     else
                        ! For bimolecular reactions
                        RATE_APP_prop(1, 3, I) = RATE_APP_prop(1, 3, I) + reaction_rates(J)*Y(reactant1_idx2)*Y(reactant2_idx2)* &
                                                 actual_gas_density/Y(product1_idx)
                     end if
                  end if
                  if (product2_idx /= no_species .and. any(REACTION_COMPOUNDS_ID(1:3, J) == product2_idx)) then
                     ! Then we look at the reactions producing reactant1 in which product2 is a reactant
                     if (reactant2_idx2 == no_species) then
                        !we then compute the rate of appearance of reactant1 removing the abundance of product2
                        RATE_APP_prop(1, 4, I) = RATE_APP_prop(1, 4, I) + reaction_rates(J)
                     else
                        ! For bimolecular reactions
                        RATE_APP_prop(1, 4, I) = RATE_APP_prop(1, 4, I) + reaction_rates(J)*Y(reactant1_idx2)*Y(reactant2_idx2)* &
                                                 actual_gas_density/Y(product2_idx)
                     end if
                  end if

                  if (product3_idx /= no_species .and. any(REACTION_COMPOUNDS_ID(1:3, J) == product3_idx)) then
                     if (reactant2_idx2 == no_species) then
                        !we then compute the rate of appearance of reactant1 removing the abundance of product3
                        RATE_APP_prop(1, 5, I) = RATE_APP_prop(1, 5, I) + reaction_rates(J)
                     else
                        ! For bimolecular reactions
                        RATE_APP_prop(1, 5, I) = RATE_APP_prop(1, 5, I) + reaction_rates(J)*Y(reactant1_idx2)*Y(reactant2_idx2)* &
                                                 actual_gas_density/Y(product3_idx)
                     end if
                  end if

                  if (product4_idx /= no_species .and. any(REACTION_COMPOUNDS_ID(1:3, J) == product4_idx)) then
                     if (reactant2_idx2 == no_species) then
                        !we then compute the rate of appearance of reactant1 removing the abundance of product4
                        RATE_APP_prop(1, 6, I) = RATE_APP_prop(1, 6, I) + reaction_rates(J)
                     else
                        ! For bimolecular reactions
                        RATE_APP_prop(1, 6, I) = RATE_APP_prop(1, 6, I) + reaction_rates(J)*Y(reactant1_idx2)*Y(reactant2_idx2)* &
                                                 actual_gas_density/Y(product4_idx)
                     end if
                  end if

                  if (product5_idx /= no_species .and. any(REACTION_COMPOUNDS_ID(1:3, J) == product5_idx)) then
                     if (reactant2_idx2 == no_species) then
                        !we then compute the rate of appearance of reactant1 removing the abundance of product5
                        RATE_APP_prop(1, 7, I) = RATE_APP_prop(1, 7, I) + reaction_rates(J)
                     else
                        ! For bimolecular reactions
                        RATE_APP_prop(1, 7, I) = RATE_APP_prop(1, 7, I) + reaction_rates(J)*Y(reactant1_idx2)*Y(reactant2_idx2)* &
                                                 actual_gas_density/Y(product5_idx)
                     end if
                  end if
               end if

               ! We do the same for the second reactant
               if (any(REACTION_COMPOUNDS_ID(4:8, J) == reactant2_idx)) then
                  ! Then we look at the reactions producing reactant2 in which the reactant1 is a reactant
                  ! and are unimolecular reactions
                  if (any(REACTION_COMPOUNDS_ID(1:3, J) == reactant1_idx)) then
                     if (reactant2_idx2 == no_species) then
                        !we then compute the rate of appearance of reactant1 removing the abundance of reactant1
                        RATE_APP_prop(2, 1, I) = RATE_APP_prop(2, 1, I) + reaction_rates(J)
                     else
                        ! For bimolecular reactions
                        RATE_APP_prop(2, 1, I) = RATE_APP_prop(2, 1, I) + reaction_rates(J)*Y(reactant1_idx2)*Y(reactant2_idx2)* &
                                                 actual_gas_density/Y(reactant1_idx)
                     end if
                  end if
                  if (product1_idx /= no_species .and. any(REACTION_COMPOUNDS_ID(1:3, J) == product1_idx)) then
                     if (reactant2_idx2 == no_species) then
                        !we then compute the rate of appearance of reactant2 removing the abundance of product1
                        RATE_APP_prop(2, 3, I) = RATE_APP_prop(2, 3, I) + reaction_rates(J)
                     else
                        ! For bimolecular reactions
                        RATE_APP_prop(2, 3, I) = RATE_APP_prop(2, 3, I) + reaction_rates(J)*Y(reactant1_idx2)*Y(reactant2_idx2)* &
                                                 actual_gas_density/Y(product1_idx)
                     end if
                  end if
                  if (product2_idx /= no_species .and. any(REACTION_COMPOUNDS_ID(1:3, J) == product2_idx)) then
                     if (reactant2_idx2 == no_species) then
                        !we then compute the rate of appearance of reactant2 removing the abundance of product2
                        RATE_APP_prop(2, 4, I) = RATE_APP_prop(2, 4, I) + reaction_rates(J)
                     else
                        ! For bimolecular reactions
                        RATE_APP_prop(2, 4, I) = RATE_APP_prop(2, 4, I) + reaction_rates(J)*Y(reactant1_idx2)*Y(reactant2_idx2)* &
                                                 actual_gas_density/Y(product2_idx)
                     end if
                  end if

                  if (product3_idx /= no_species .and. any(REACTION_COMPOUNDS_ID(1:3, J) == product3_idx)) then
                     if (reactant2_idx2 == no_species) then
                        !we then compute the rate of appearance of reactant2 removing the abundance of product3
                        RATE_APP_prop(2, 5, I) = RATE_APP_prop(2, 5, I) + reaction_rates(J)
                     else
                        ! For bimolecular reactions
                        RATE_APP_prop(2, 5, I) = RATE_APP_prop(2, 5, I) + reaction_rates(J)*Y(reactant1_idx2)*Y(reactant2_idx2)* &
                                                 actual_gas_density/Y(product3_idx)
                     end if
                  end if

                  if (product4_idx /= no_species .and. any(REACTION_COMPOUNDS_ID(1:3, J) == product4_idx)) then
                     if (reactant2_idx2 == no_species) then
                        !we then compute the rate of appearance of reactant2 removing the abundance of product4
                        RATE_APP_prop(2, 6, I) = RATE_APP_prop(2, 6, I) + reaction_rates(J)
                     else
                        ! For bimolecular reactions
                        RATE_APP_prop(2, 6, I) = RATE_APP_prop(2, 6, I) + reaction_rates(J)*Y(reactant1_idx2)*Y(reactant2_idx2)* &
                                                 actual_gas_density/Y(product4_idx)
                     end if
                  end if

                  if (product5_idx /= no_species .and. any(REACTION_COMPOUNDS_ID(1:3, J) == product5_idx)) then
                     if (reactant2_idx2 == no_species) then
                        !we then compute the rate of appearance of reactant2 removing the abundance of product5
                        RATE_APP_prop(2, 7, I) = RATE_APP_prop(2, 7, I) + reaction_rates(J)
                     else
                        ! For bimolecular reactions
                        RATE_APP_prop(2, 7, I) = RATE_APP_prop(2, 7, I) + reaction_rates(J)*Y(reactant1_idx2)*Y(reactant2_idx2)* &
                                                 actual_gas_density/Y(product5_idx)
                     end if
                  end if
                  !                 if (RATE_APP(reactant1_idx) == 0.D0) write(*,*) REACTION_COMPOUNDS_NAMES(:,i)

               end if

            end do
            !write(*,*) REACTION_COMPOUNDS_NAMES(:,I), RATE_APP_prop(1,2,I)
         end do
      end if

      YDOT(1:nb_species) = YD2(1:nb_species)

      return
   end subroutine get_temporal_derivatives

   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   !> @author
   !> Valentine Wakelam
   !
   !> @date 2012
   !
   ! DESCRIPTION:
   !> @brief Constant reactions rates with respect to abundances.
   !! Reactions coefficient formally dependent on the abundances Y are
   !! computed in a companion subroutine: set_dependant_rates
   !! Grain surface reactions, self shielding, etc...
   !
   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   subroutine set_constant_rates()

      use global_variables

      ! Locals
      real(double_precision) :: T300, TI, TSQ
      integer :: nsta, nfin
      integer :: k, j, w, m, n
      integer, dimension(10) :: indice
      real(double_precision), dimension(10) :: distmin, distmax
      real(double_precision) :: activ
      real(double_precision) :: barr
      real(double_precision) :: tunneling_rate

      T300 = actual_gas_temp/300.0d0
      TI = 1.0d00/actual_gas_temp
      TSQ = sqrt(actual_gas_temp)
      EVAPORATION_RATES = 0.0D0
      EVAPORATION_RATES_H2 = 0.0D0

      !------------------------------------------------------------
      !
      !      --- GAS PHASE REACTIONS
      !
      !------------------------------------------------------------

      !-------------------------------------------------------------
      !  (0) Gas phase reactions with grains (s-1)
      !-------------------------------------------------------------

      do J = type_id_start(0), type_id_stop(0)
         reaction_rates(J) = RATE_A(J)*(T300**RATE_B(J))
      end do

      !-------------------------------------------------------------
      !  (10-11) Ad-hoc formation of h2 on grains when
      !          is_grain_reactions = 0 is_h2_adhoc_form = 1
      !
      !  Comments:
      !     - In the case is_grain_reactions = 0 we still need the formation
      !     of H on the grains this is done with the XH species
      !     through those reactions type
      !     - When the adhoc h2 formation is activated 1/2 of
      !     the adsorbed H are availables for grain reactions
      !     (other than h2 formation) and 1/2 for the formation of h2
      !-------------------------------------------------------------

      if ((IS_GRAIN_REACTIONS == 0) .or. (IS_H2_ADHOC_FORM == 1)) then

         do J = type_id_start(10), type_id_stop(10)
            reaction_rates(J) = RATE_A(J)*1.186D7*exp(225.0D0/actual_gas_temp)**(-1)*GTODN/actual_gas_density
            ! when the adhoc h2 formation is activated 1/2 of the adsorbed H are availables for grain reactions (other than h2 formation) and
            ! 1/2 for the formation of h2
            if (IS_H2_ADHOC_FORM == 1) reaction_rates(J) = 0.5D+00*reaction_rates(J)
         end do

         do J = type_id_start(11), type_id_stop(11)
            reaction_rates(J) = RATE_A(J)*(T300**RATE_B(J))*actual_gas_density/GTODN
         end do

      end if

      !-------------------------------------------------------------
      !  (1) Photodissoc/ionisation with cosmic and X rays (s-1)
      !-------------------------------------------------------------

      do J = type_id_start(1), type_id_stop(1)
         reaction_rates(J) = RATE_A(J)*actual_zeta
      end do

      !-------------------------------------------------------------
      !  (4-8) Bimolecular gas phase reactions
      !        Several possible formula:
      !         - Kooij (modified Arhenius) - formula = 3
      !         - Ionpol1 - formula = 4
      !         - Ionpol2 - formula = 5
      !-------------------------------------------------------------

      W = 1
      NSTA = 0
      NFIN = 0
      distmin(:) = 9999.0d0
      distmax(:) = 9999.0d0
      do J = 4, 8
         if ((type_id_start(J) /= 0) .and. (NSTA == 0)) NSTA = J
         if (type_id_stop(J) /= 0) NFIN = J
      end do
      do J = type_id_start(NSTA), type_id_stop(NFIN)

         !---------------  Kooij (modified Arhenius) - formula = 3
         if (RATE_FORMULA(J) == 3) then
            ! Check for temperature boundaries
            if (actual_gas_temp < REACTION_TMIN(J)) then
               reaction_rates(J) = RATE_A(J)*((REACTION_TMIN(J)/300.0D0)**RATE_B(J))*exp(-RATE_C(J)/REACTION_TMIN(J))
            else if (actual_gas_temp > REACTION_TMAX(J)) then
               reaction_rates(J) = RATE_A(J)*((REACTION_TMAX(J)/300.0D0)**RATE_B(J))*exp(-RATE_C(J)/REACTION_TMAX(J))
            else
               reaction_rates(J) = RATE_A(J)*(T300**RATE_B(J))*exp(-RATE_C(J)/actual_gas_temp)
            end if

            ! Check for the presence of several rate coefficients present in the network for the
            ! the same reaction
            if (REACTION_ID(J + 1) == REACTION_ID(J)) then
               INDICE(W) = J
               distmin(w) = REACTION_TMIN(j) - actual_gas_temp
               distmax(w) = actual_gas_temp - REACTION_TMAX(j)
               W = W + 1
            end if

            if ((REACTION_ID(J + 1) /= REACTION_ID(J)) .and. (W /= 1)) then

               INDICE(W) = J
               distmin(w) = REACTION_TMIN(j) - actual_gas_temp
               distmax(w) = actual_gas_temp - REACTION_TMAX(j)

               do M = 1, W
                  N = INDICE(M)
                  !if(IT==1) write(*,*) N,M, REACTION_COMPOUNDS_NAMES(:,N), REACTION_TMIN(N), REACTION_TMAX(N),distmin(M),distmax(M)
                  if (actual_gas_temp < REACTION_TMIN(N)) reaction_rates(N) = 0.0d0
                  if (actual_gas_temp > REACTION_TMAX(N)) reaction_rates(N) = 0.0d0
               end do

               if (maxval(reaction_rates(indice(1:w))) < 1.0d-99) then

                  if (minval(abs(distmin)) < minval(abs(distmax))) then
                     N = indice(minloc(abs(distmin), dim=1))
                     reaction_rates(N) = RATE_A(N)*((REACTION_TMIN(N)/300.0D0)**RATE_B(N))*exp(-RATE_C(N)/REACTION_TMIN(N))
                  else
                     N = indice(minloc(abs(distmax), dim=1))
                     reaction_rates(N) = RATE_A(N)*((REACTION_TMAX(N)/300.0D0)**RATE_B(N))*exp(-RATE_C(N)/REACTION_TMAX(N))
                  end if
               end if

               W = 1
               INDICE(:) = 0
               distmin(:) = 9999.0d0
               distmax(:) = 9999.0d0
            end if
         end if

         !---------------  Ionpol1 - formula = 4
         if (RATE_FORMULA(J) == 4) then
            reaction_rates(J) = RATE_A(J)*RATE_B(J)*(0.62d0 + 0.4767d0*RATE_C(J)*((300.0D0/actual_gas_temp)**0.5))

            ! Check for temperature boundaries
            if (actual_gas_temp < REACTION_TMIN(J)) then
               reaction_rates(J) = RATE_A(J)*RATE_B(J)*(0.62d0 + 0.4767d0*RATE_C(J)*((300.0D0/REACTION_TMIN(J))**0.5))
            end if
            if (actual_gas_temp > REACTION_TMAX(J)) then
               reaction_rates(J) = RATE_A(J)*RATE_B(J)*(0.62d0 + 0.4767d0*RATE_C(J)*((300.0D0/REACTION_TMAX(J))**0.5))
            end if

            ! Check for the presence of several rate coefficients present in the network for the
            ! the same reaction
            if (REACTION_ID(J + 1) == REACTION_ID(J)) then
               INDICE(W) = J
               distmin(w) = REACTION_TMIN(j) - actual_gas_temp
               distmax(w) = actual_gas_temp - REACTION_TMAX(j)
               W = W + 1
            end if

            if ((REACTION_ID(J + 1) /= REACTION_ID(J)) .and. (W /= 1)) then

               INDICE(W) = J
               distmin(w) = REACTION_TMIN(j) - actual_gas_temp
               distmax(w) = actual_gas_temp - REACTION_TMAX(j)

               do M = 1, W
                  N = INDICE(M)
                  if (actual_gas_temp < REACTION_TMIN(N)) reaction_rates(N) = 0.0d0
                  if (actual_gas_temp > REACTION_TMAX(N)) reaction_rates(N) = 0.0d0
               end do

               if (maxval(reaction_rates(indice(1:w))) < 1.0d-99) then
                  if (minval(abs(distmin)) < minval(abs(distmax))) then
                     N = indice(minloc(abs(distmin), dim=1))
                     reaction_rates(N) = RATE_A(N)*RATE_B(N)*(0.62d0 + 0.4767d0*RATE_C(N)*((300.0D0/REACTION_TMIN(N))**0.5))
                  else
                     N = indice(minloc(abs(distmax), dim=1))
                     reaction_rates(N) = RATE_A(N)*RATE_B(N)*(0.62d0 + 0.4767d0*RATE_C(N)*((300.0D0/REACTION_TMAX(N))**0.5))
                  end if
               end if

               W = 1
               INDICE(:) = 0
               distmin(:) = 9999.0d0
               distmax(:) = 9999.0d0
            end if
         end if

         !---------------  Ionpol2 - formula = 5
         if (RATE_FORMULA(J) == 5) then

            ! Check for temperature boundaries and apply the formula in consequence
            if (actual_gas_temp < REACTION_TMIN(J)) then
               reaction_rates(J) = RATE_A(J)*RATE_B(J)*((1.0d0 + 0.0967*RATE_C(J)*(300.0D0/REACTION_TMIN(J))**0.5) + &
                                                        (RATE_C(J)**2*300.0d0/(10.526*REACTION_TMIN(J))))
            else if (actual_gas_temp > REACTION_TMAX(J)) then
               reaction_rates(J) = RATE_A(J)*RATE_B(J)*((1.0d0 + 0.0967*RATE_C(J)*(300.0D0/REACTION_TMAX(J))**0.5) + &
                                                        (RATE_C(J)**2*300.0d0/(10.526*REACTION_TMAX(J))))
            else
               reaction_rates(J) = RATE_A(J)*RATE_B(J)*((1.0d0 + 0.0967*RATE_C(J)*(300.0D0/actual_gas_temp)**0.5) + &
                                                        (RATE_C(J)**2*300.0d0/(10.526*actual_gas_temp)))
            end if

            ! Check for the presence of several rate coefficients present in the network for the
            !! the same reaction
            if (REACTION_ID(J + 1) == REACTION_ID(J)) then
               INDICE(W) = J
               distmin(w) = REACTION_TMIN(j) - actual_gas_temp
               distmax(w) = actual_gas_temp - REACTION_TMAX(j)
               W = W + 1
            end if

            if ((REACTION_ID(J + 1) /= REACTION_ID(J)) .and. (W /= 1)) then

               INDICE(W) = J
               distmin(w) = REACTION_TMIN(j) - actual_gas_temp
               distmax(w) = actual_gas_temp - REACTION_TMAX(j)

               do M = 1, W
                  N = INDICE(M)
                  if (actual_gas_temp < REACTION_TMIN(N)) reaction_rates(N) = 0.0d0
                  if (actual_gas_temp > REACTION_TMAX(N)) reaction_rates(N) = 0.0d0
               end do

               if (maxval(reaction_rates(indice(1:w))) < 1.0d-99) then
                  if (minval(abs(distmin)) < minval(abs(distmax))) then
                     N = indice(minloc(abs(distmin), dim=1))
                     reaction_rates(N) = RATE_A(N)*RATE_B(N)*((1.0d0 + 0.0967*RATE_C(N)*(300.0D0/REACTION_TMIN(N))**0.5) + &
                                                              (RATE_C(N)**2*300.0d0/(10.526*REACTION_TMIN(N))))
                  else
                     N = indice(minloc(abs(distmax), dim=1))
                     reaction_rates(N) = RATE_A(N)*RATE_B(N)*((1.0d0 + 0.0967*RATE_C(N)*(300.0D0/REACTION_TMAX(N))**0.5) + &
                                                              (RATE_C(N)**2*300.0d0/(10.526*REACTION_TMAX(N))))
                  end if
               end if

               W = 1
               INDICE(:) = 0
               distmin(:) = 9999.0d0
               distmax(:) = 9999.0d0
            end if
         end if

         ! VW Oct 2017 - Reduced network
         !---------------  New formula - formula = 7
         if (RATE_FORMULA(J) == 7) then
            if (behavior_flags%enable_rate_d .eqv. .false.) then
               print *, 'Support for 4 column rates not enabled'
               stop 7
            end if
            reaction_rates(J) = RATE_A(J)*(T300**RATE_B(J))*RATE_D(J)/(RATE_D(J) + exp(RATE_C(J)/actual_gas_temp))
         end if

         ! VW Oct 2017 - Reduced network
         !---------------  New formula - formula = 8
         if (RATE_FORMULA(J) == 8) then
            if (behavior_flags%enable_rate_d .eqv. .false.) then
               print *, 'Support for 4 column rates not enabled'
               stop 8
            end if
            reaction_rates(J) = RATE_A(J)*(T300**RATE_B(J))*exp(RATE_C(J)/actual_gas_temp)/(RATE_D(J) + exp(RATE_C(J)/actual_gas_temp))
         end if
      end do

      !------------------------------------------------------------
      !
      !      --- GRAIN REACTIONS
      !
      !------------------------------------------------------------

      if (IS_GRAIN_REACTIONS /= 0) then

         !-------------------------------------------------------------
         !  (15) Thermal evaporation (s-1)
         !-------------------------------------------------------------

         do J = type_id_start(15), type_id_stop(15)
            reaction_rates(J) = RATE_A(J)*branching_ratio(J)*VIBRATION_FREQUENCY(reactant_1_idx(J))*exp(-BINDING_ENERGY(reactant_1_idx(J))/ &
                                                                                                        actual_dust_temp)
            EVAPORATION_RATES(reactant_1_idx(J)) = EVAPORATION_RATES(reactant_1_idx(J)) + reaction_rates(J)
            if (species_name(reactant_1_idx(J)) == YJH2) EVAPORATION_RATES_H2 = RATE_A(J)*branching_ratio(J)* &
                                                                                VIBRATION_FREQUENCY(reactant_1_idx(J))*exp(-ED_H2/actual_dust_temp)
         end do

         !-------------------------------------------------------------
         !  (16) Cosmic-ray evaporation (s-1)
         !-------------------------------------------------------------

         do J = type_id_start(16), type_id_stop(16)
            reaction_rates(J) = RATE_A(J)*branching_ratio(J)*(actual_zeta/1.3D-17) &
                                *VIBRATION_FREQUENCY(reactant_1_idx(J))*FE_IONISATION_RATE*CR_PEAK_DURATION &
                                *exp(-BINDING_ENERGY(reactant_1_idx(J))/CR_PEAK_GRAIN_TEMP)

            if (grain_radius > 1.0D-4) reaction_rates(J) = 0.0D0

            EVAPORATION_RATES(reactant_1_idx(J)) = EVAPORATION_RATES(reactant_1_idx(J)) + reaction_rates(J)
            if (species_name(reactant_1_idx(J)) == YJH2) EVAPORATION_RATES_H2 = EVAPORATION_RATES_H2 + RATE_A(J)*branching_ratio(J)* &
                                                                                (actual_zeta/1.3D-17)*VIBRATION_FREQUENCY(reactant_1_idx(J))* &
                                                                                FE_IONISATION_RATE*CR_PEAK_DURATION*exp(-ED_H2/CR_PEAK_GRAIN_TEMP)

         end do

         !-------------------------------------------------------------
         !  (98) Test the storage of H2S under a refractory form
         !-------------------------------------------------------------

         !  if (type_id_start(98).ne.0) then
         !    do j=type_id_start(98),type_id_stop(98)
         !      reaction_rates(J)=RATE_A(J)*(T300**RATE_B(J))*EXP(-RATE_C(J)*TI)
         !    enddo
         !  endif

         !-------------------------------------------------------------
         !  Set diffusion and evaporation rates (s-1)
         !-------------------------------------------------------------

         do K = 1, nb_species
            THERMAL_HOPING_RATE(K) = VIBRATION_FREQUENCY(K)*exp(-DIFFUSION_BARRIER(K)/actual_dust_temp)/nb_sites_per_grain
            !     CR_HOPING_RATE(K)=VIBRATION_FREQUENCY(K)*EXP(-DIFFUSION_BARRIER(K)/CR_PEAK_GRAIN_TEMP)/nb_sites_per_grain * &
            !     (actual_zeta / 1.3D-17) * FE_IONISATION_RATE * CR_PEAK_DURATION
            !     if (is_crid.NE.0) THERMAL_HOPING_RATE(K)=VIBRATION_FREQUENCY(K)*EXP(-DIFFUSION_BARRIER(K)/actual_dust_temp) &
            !                       /nb_sites_per_grain + CR_HOPING_RATE(K)
         end do

         !-------------------------------------------------------------
         !  (31) Complex reactions
         !       - Reactions like JC-X->JCX and JCH-X->JCHX
         !       - Choose fastest between thermal hooping and tunneling (0.4 < a < 0.5 Angstrom)
         !         a is set to 1 Angtrom for the moment (ACM in nls_control.d)
         !-------------------------------------------------------------

         if (type_id_start(31) /= 0) then
            do J = type_id_start(31), type_id_stop(31)
               tunneling_rate = TUNNELING_RATE_TYPE_2(reactant_1_idx(J))/nb_sites_per_grain
               BARR = 1.0d0
               ! --------- Calculate activation energy barrier multiplier
               if (RATE_C(J) >= 1.0D-40) then
                  ACTIV = RATE_C(J)/actual_dust_temp
                  ! ------------ Choose fastest of classical or tunnelling
                  if (ACTIV > SURF_REACT_PROBA(J)) ACTIV = SURF_REACT_PROBA(J)
                  BARR = exp(-ACTIV)
               end if
               if (tunneling_rate > THERMAL_HOPING_RATE(reactant_1_idx(J))) then
                  reaction_rates(J) = RATE_A(J)*branching_ratio(J)*tunneling_rate*BARR
               else
                  reaction_rates(J) = RATE_A(J)*branching_ratio(J)*THERMAL_HOPING_RATE(reactant_1_idx(J))*BARR
               end if
               if (is_er_cir == 0) reaction_rates(J) = 0.0d+00
            end do
         end if

      end if

      !-------------------------------------------------------------
      !       When dust is turned off, zero all dust rates
      !-------------------------------------------------------------

      if ((IS_GRAIN_REACTIONS == 0) .and. (.not. (first_step_done))) then
         do J = type_id_start(14), type_id_stop(99)
            reaction_rates(J) = 0.0d0
            branching_ratio(J) = 0.0d0
         end do
      end if

      return
   end subroutine set_constant_rates

   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   !> @author
   !> Valentine Wakelam
   !
   !> @date 2012
   !
   ! DESCRIPTION:
   !> @brief Set Reactions coefficient formally dependent on the abundances Y.
   !! Grain surface reactions, self shielding, etc...
   !
   ! EVAPORATION_RATES_TEMPO was created because this subroutine is called several times
   ! during the run of one model
   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   subroutine set_dependant_rates(Y)
      use global_variables
      use shielding

      ! Inputs
      real(double_precision), intent(in), dimension(nb_species) :: Y !< [in] abundances (relative to H) [number ratio]

      ! Locals
      real(double_precision) :: ACTIV !< [no unit] ratio between the energy barrier (in K) and the temperature of the grain
      real(double_precision) :: BARR !< Probability to cross the barrier (interim calculation variable) TODO unit?
      real(double_precision) :: DIFF !< TODO description/units ???
      !  real(double_precision) :: ACTIVCR !< [no unit] ratio between the energy barrier (in K) and the peak temperature of the grain when hit by a cosmic ray
      !  real(double_precision) :: BARRCR !< TODO description/units ???
      !  real(double_precision) :: DIFFCR !< TODO description/units ???
      real(double_precision) :: PROBH2H2 ! probability for the encounter desorption process.
      real(double_precision) :: TETABIS, TETABIS1, TETABIS2, TETABIS3
      !!  real(double_precision) :: T300, TI, TSQ
      real(double_precision) :: TSQ
      !  real(double_precision) :: YMOD1, YMOD2
      integer :: IMOD1 !< modify rate flag for reactant 1
      integer :: IMOD2 !< modify rate flag for reactant 2
      integer :: j, l, m
      real(double_precision) :: tunneling_rate
      !  integer :: NGS,NEA,NPATH,NEVAP,ATOMS
      !  real(double_precision) :: SMA,REDMAS,EVFRAC,DHFSUM,SUM1,SUM2
      !  real(double_precision) :: SUM1,SUM2
      !  integer :: i,k,n4, n5, n6
      !  real(double_precision), dimension(nb_species) :: SMASS

      real(double_precision) :: ab_tot !< Sum of all abundances on grain (surface+mantle)
      real(double_precision) :: ab_surf !< Sum of all abundances on grain surface
      real(double_precision) :: ab_mant !< Sum of all abundances on grain mantle
      real(double_precision) :: ab_lay !< Abundance in 1 layer
      real(double_precision) :: sumlaysurf
      real(double_precision) :: sumlaymant

      real(double_precision) :: MLAY !< Number of layers from which species can desorb
      real(double_precision) :: SUMLAY !< Total number of layers on the grain surface
      real(double_precision) :: UVCR !< Scaling factor for CR generated UV
      !! The reference used is 1.3x10^-17 s-1
      real(double_precision) :: cond

      real(double_precision) :: abH2O !< H2O abundance on grains surface
      real(double_precision) :: abNH3 !< NH3 abundance on grains surface
      real(double_precision) :: abCO2 !< CO2 abundance on grains surface
      real(double_precision) :: abCH4 !< CH4 abundance on grains surface
      real(double_precision) :: abCH3OH !< CH3OH abundance on grains surface
      real(double_precision) :: abCO !< CO abundance on grains surface

      real(double_precision) :: prob_reac, prob_deso, prob_diff

      ! For the bilinear interpolation of the shielding function of CO and N2
      real(double_precision) :: int
      real(double_precision) :: denom
      real(double_precision) :: x1, x2
      real(double_precision) :: xp, yp
      real(double_precision) :: y1, y2
      real(double_precision) :: r1, r2
      real(double_precision) :: f11, f21, f12, f22

      ! Define a few parameters from the gas temperature
      TSQ = sqrt(actual_gas_temp) ! used in the accretion rate and Eley-Rideal calculation rate

      ! Setting to zero some temporary tables of evaporation rates (summing all evaporation types)
      EVAPORATION_RATES_TEMPO(:) = 0.0D0
      EVAPORATION_RATES_TEMPO_H2 = 0.0D0

      !!!!!!!!!
      ! Computation of coefficients of collision for the accretion rate for all species (itype 99)
      cond = PI*grain_radius*grain_radius*sqrt(8.0d0*K_B/PI/AMU)
      do J = 1, nb_species
         ACC_RATES_PREFACTOR(J) = COND*STICK_SPEC(J)/sqrt(SPECIES_MASS(J))
      end do
      !!!!!!!!!!

      ! Computing or storing the abundance of the main ice constituents, used for the Eley-Rideal calculations
      ab_tot = 0.0D+00
      ab_surf = 0.0D+00
      ab_mant = 0.0D+00
      abCO = 0.0D+00
      abH2O = 0.0D+00
      abNH3 = 0.0D+00
      abCH4 = 0.0D+00
      abCH3OH = 0.0D+00

      do J = nb_gaseous_species + 1, nb_species
         ab_tot = ab_tot + Y(j)
         if (species_name(j) (1:1) == "J") ab_surf = ab_surf + Y(j)
         if (species_name(j) (1:1) == "K") ab_mant = ab_mant + Y(j)
         if (species_name(J) == 'JCO        ') abCO = Y(J)
         if (species_name(J) == 'JH2O       ') abH2O = Y(J)
         if (species_name(J) == 'JNH3       ') abNH3 = Y(J)
         if (species_name(J) == 'JCO2       ') abCO2 = Y(J)
         if (species_name(J) == 'JCH4       ') abCH4 = Y(J)
         if (species_name(J) == 'JCH3OH     ') abCH3OH = Y(J)
      end do

      ! Abundance of molecules that can be contained in one monolayer
      ab_lay = nb_sites_per_grain/GTODN

      ! Number of monolayers defining the surface
      MLAY = 2.0d0

      ! Calculation of the number of total monolayers on the grains
      SUMLAY = ab_tot*GTODN/nb_sites_per_grain

      ! Calculation of the number of monolayers on the surface
      sumlaysurf = ab_surf*GTODN/nb_sites_per_grain

      ! Calculation of the number of total monolayers in the mantle
      sumlaymant = ab_mant*GTODN/nb_sites_per_grain

      ! Scaling of UVCR with the actual zeta
      UVCR = actual_zeta/1.000d-17

      !------------------------------------------------------------
      !
      !      --- GAS PHASE REACTIONS
      !
      !------------------------------------------------------------

      !-------------------------------------------------------------
      !  BEGINNING
      !   (2) Gas phase photodissociations/ionisations by UV induced
      !      by cosmic rays.
      !      Now it takes into account the abundance of H2 but it
      !      still assumes that the albedo of the grains is 0.5,
      !      hence the 0.5 in the equation. Check Wakelam et al. (2012)
      !      to understand the formula. This is now time dependent but
      !      it changes if zeta changes with time.
      !-------------------------------------------------------------

      do J = type_id_start(2), type_id_stop(2)
         reaction_rates(J) = RATE_A(J)*actual_zeta*Y(INDH2)/0.5D0
      end do

      !------------------------------------------------------------
      !
      !  END
      !   (2) Gas phase photodissociations/ionisations by UV induced
      !      by cosmic rays.
      !
      !------------------------------------------------------------

      !-------------------------------------------------------------
      !  BEGINNING
      !  (3) Gas phase photodissociations/ionisations by UV of H2, CO
      !      and N2
      !      The treatment for the H2 and CO photodissociation was
      !      corrected for larger and smaller values of H2, CO column
      !      densities and Av not in the data tables.
      !-------------------------------------------------------------

      if (type_id_stop(3) /= 0) then
         do J = type_id_start(3), type_id_stop(3)
            reaction_rates(J) = RATE_A(J)*exp(-RATE_C(J)*actual_av)*UV_FLUX

            ! MODIFY THE H2, CO and N2 PHOTODISSOCIATION if flags are activated
            ! ====== H2 self-shielding
            if ((REACTION_COMPOUNDS_NAMES(1, J) == YH2) .and. (is_absorption_h2 == 1)) then
               TETABIS = 1.0D0

               ! ======= Linear extrapolation of the shielding factors
               do L = 1, NL1 - 1
                  if ((N1H2(L) <= NH2) .and. (N1H2(L + 1) >= NH2)) then
                     TETABIS = T1H2(L) + (NH2 - N1H2(L))*(T1H2(L + 1) - T1H2(L))/(N1H2(L + 1) - N1H2(L))
                  end if
               end do
               if (NH2 > N1H2(NL1)) TETABIS = T1H2(NL1)

               reaction_rates(J) = 2.54D-11*TETABIS
               reaction_rates(J) = reaction_rates(J)*UV_FLUX
            end if

            ! ====== the CO self-shielding (2 prescription)
            if (REACTION_COMPOUNDS_NAMES(1, J) == YCO) then

               ! --- Self shielding of CO from Lee et al. (1996) ---
               if (is_absorption_co == 1) then

                  TETABIS1 = 1.0D0
                  TETABIS2 = 1.0D0
                  TETABIS3 = 1.0D0

                  ! Linear extrapolation of the three shileding factors
                  do L = 1, NL2 - 1
                     if ((N2CO(L) <= NCO) .and. (N2CO(L + 1) >= NCO)) then
                        TETABIS2 = T2CO(L) + (NCO - N2CO(L))*(T2CO(L + 1) - T2CO(L)) &
                                   /(N2CO(L + 1) - N2CO(L))
                     end if
                  end do

                  do L = 1, NL3 - 1
                     if ((N2H2(L) <= NH2) .and. (N2H2(L + 1) >= NH2)) then
                        TETABIS1 = T2H2(L) + (NH2 - N2H2(L))*(T2H2(L + 1) - T2H2(L))/(N2H2(L + 1) - N2H2(L))
                     end if
                     if ((AV2(L) <= actual_av) .and. (AV2(L + 1) >= actual_av)) then
                        TETABIS3 = T2AV(L) + (actual_av - AV2(L))*(T2AV(L + 1) - T2AV(L))/(AV2(L + 1) - AV2(L))
                     end if
                  end do

                  ! Saturate the rate coefficient if necessary (when density or Av are out of
                  ! the shielding array, from the photodiss files)

                  if (NCO > N2CO(NL2)) TETABIS2 = T2CO(NL2)
                  if (NH2 > N2H2(NL3)) TETABIS1 = T2H2(NL3)
                  if (actual_av > AV2(NL3)) TETABIS3 = T2AV(NL3)

                  reaction_rates(J) = 1.03D-10*TETABIS1*TETABIS2*TETABIS3

                  reaction_rates(J) = reaction_rates(J)*UV_FLUX

                  ! --- Self shielding of CO from Visser et al. (2009) ---
               else if (is_absorption_co == 2) then
                  int = 1.0D+00
                  if (nco > nco_co(47)) nco = nco_co(47) ! nco = max(nco_co) if greater than max(nco_co)
                  if (nh2 > nh2_co(42)) nh2 = nh2_co(42) ! nh2 = max(nh2_co) if greater than max(nh2_co)
                  do l = 1, 46
                     if ((nco_co(l) <= nco) .and. (nco_co(l + 1) >= nco)) then
                        do m = 1, 41
                           if ((NH2_co(m) <= nh2) .and. (NH2_co(m + 1) >= nh2)) then

                              ! Bilinear interpolation of the CO shielding function
                              xp = nh2
                              yp = nco

                              x1 = nh2_co(m)
                              x2 = nh2_co(m + 1)

                              y1 = nco_co(l)
                              y2 = nco_co(l + 1)

                              f11 = shielding_function_co(m, l)
                              f21 = shielding_function_co(m + 1, l)
                              f12 = shielding_function_co(m, l + 1)
                              f22 = shielding_function_co(m + 1, l + 1)

                              denom = x2 - x1
                              r1 = (x2 - xp)*f11 + (xp - x1)*f21
                              r1 = r1/denom
                              r2 = (x2 - xp)*f12 + (xp - x1)*f22
                              r2 = r2/denom

                              denom = y2 - y1
                              int = (y2 - yp)*r1 + (yp - y1)*r2
                              int = int/denom

                           end if
                        end do
                     end if
                  end do
                  reaction_rates(J) = reaction_rates(J)*int
               end if
            end if

            ! ====== N2 self-shielding
            if ((REACTION_COMPOUNDS_NAMES(1, J) == YN2) .and. (is_absorption_n2 == 1)) then
               int = 1.0D+00
               if (nn2 > nn2_n2(46)) nn2 = nn2_n2(46) ! nn2 = max(nn2_n2) if greater than max(nn2_n2)
               if (nh2 > nh2_n2(46)) nh2 = nn2_n2(46) ! nh2 = max(nh2_n2) if greater than max(nh2_n2)
               do l = 1, 45
                  if ((nn2_n2(l) <= nn2) .and. (nn2_n2(l + 1) >= nn2)) then
                     do m = 1, 45
                        if ((nh2_n2(m) <= nh2) .and. (nh2_n2(m + 1) >= nh2)) then

                           ! Bilinear interpolation of the N2 shielding function
                           xp = nh2
                           yp = nn2

                           x1 = nh2_n2(m)
                           x2 = nh2_n2(m + 1)

                           y1 = nn2_n2(l)
                           y2 = nn2_n2(l + 1)

                           f11 = shielding_function_n2_nh1e20(m, l)
                           f21 = shielding_function_n2_nh1e20(m + 1, l)
                           f12 = shielding_function_n2_nh1e20(m, l + 1)
                           f22 = shielding_function_n2_nh1e20(m + 1, l + 1)

                           denom = x2 - x1
                           r1 = (x2 - xp)*f11 + (xp - x1)*f21
                           r1 = r1/denom
                           r2 = (x2 - xp)*f12 + (xp - x1)*f22
                           r2 = r2/denom

                           denom = y2 - y1
                           int = (y2 - yp)*r1 + (yp - y1)*r2
                           int = int/denom
                        end if
                     end do
                  end if
               end do
               reaction_rates(J) = reaction_rates(J)*int
            end if
         end do
      end if

      !------------------------------------------------------------
      !
      !  END
      !   (2) Gas phase photodissociations/ionisations by UV induced
      !      by cosmic rays.
      !
      !------------------------------------------------------------

      !------------------------------------------------------------
      !
      !      --- GRAIN REACTIONS
      !
      !------------------------------------------------------------

      if (IS_GRAIN_REACTIONS /= 0) then

         !-------------------------------------------------------------
         !  (99) Accretion rates on grain surfaces
         !-------------------------------------------------------------

         do J = type_id_start(99), type_id_stop(99)

            ! ========= Set accretion rates
            ! Calling special cases for H and H2
            if ((species_name(reactant_1_idx(J)) == YH) .or. (species_name(reactant_1_idx(J)) == YH2)) then
               call sticking_special_cases(j, sumlay)
            end if

            ! Compute accretion rates for other species
            ACCRETION_RATES(reactant_1_idx(J)) = ACC_RATES_PREFACTOR(reactant_1_idx(J))*TSQ*Y(reactant_1_idx(J))*actual_gas_density

            ! when the adhoc h2 formation is activated 1/2 of the adsorbed H are availables for grain reactions (other than h2 formation) and
            ! 1/2 for the formation of h2
            if ((IS_H2_ADHOC_FORM == 1) .and. (species_name(reactant_1_idx(J)) == YH)) then
               ACCRETION_RATES(reactant_1_idx(J)) = 0.5D+00*ACCRETION_RATES(reactant_1_idx(J))
            end if

            ! Special cases when Eley-Rideal and complex induced reactions are activated. The computation depends on the ice composition
            if (is_er_cir /= 0) then

               if (REACTION_COMPOUNDS_NAMES(1, J) == "C          " .and. REACTION_COMPOUNDS_NAMES(4, J) == "JC         ") then
                  if (ab_surf <= ab_lay) then
                     ACCRETION_RATES(reactant_1_idx(J)) = ACCRETION_RATES(reactant_1_idx(J))* &
                                                          (1.0D+00 - (abH2O + abCO2 + abNH3 + abCH3OH + abCH4)/ab_lay)
                  else
                     ACCRETION_RATES(reactant_1_idx(J)) = ACCRETION_RATES(reactant_1_idx(J))* &
                                                          (1.0D+00 - (abH2O + abCO2 + abNH3 + abCH3OH + abCH4)/ab_surf)
                  end if
               end if

               if (REACTION_COMPOUNDS_NAMES(1, J) == "CH         " .and. REACTION_COMPOUNDS_NAMES(4, J) == "JCH        ") then
                  if (ab_surf <= ab_lay) then
                     ACCRETION_RATES(reactant_1_idx(J)) = ACCRETION_RATES(reactant_1_idx(J))* &
                                                          (1.0D+00 - (abH2O + abNH3 + abCH3OH)/ab_lay)
                  else
                     ACCRETION_RATES(reactant_1_idx(J)) = ACCRETION_RATES(reactant_1_idx(J))* &
                                                          (1.0D+00 - (abH2O + abNH3 + abCH3OH)/ab_surf)
                  end if
               end if

               if (REACTION_COMPOUNDS_NAMES(1, J) == "O          " .and. REACTION_COMPOUNDS_NAMES(4, J) == "JO         ") then
                  if (ab_surf <= ab_lay) then
                     ACCRETION_RATES(reactant_1_idx(J)) = ACCRETION_RATES(reactant_1_idx(J))*(1.0D+00 - abCO/ab_lay)
                  else
                     ACCRETION_RATES(reactant_1_idx(J)) = ACCRETION_RATES(reactant_1_idx(J))*(1.0D+00 - abCO/ab_surf)
                  end if
               end if

            end if

            ! in the case of ITYPE 99, reactant_2_idx(J) is not the second reactant of the reaction but the result of the
            ! adsorption
            ! WV MARCH 2022 I AM NOT SURE TO UNDERSTAND THIS AND WHY THE LINE BELOW.
            ACCRETION_RATES(reactant_2_idx(J)) = ACCRETION_RATES(reactant_1_idx(J))
            reaction_rates(J) = RATE_A(J)*branching_ratio(J)*ACCRETION_RATES(reactant_1_idx(J))/Y(reactant_1_idx(J))/GTODN
         end do

         !-------------------------------------------------------------
         !  (66) Photodesorption by external UV
         !       1.d8 is I_ISRF-FUV from
         !       Oberg et al. 2007, ApJ, 662, 23
         !-------------------------------------------------------------

         if (type_id_start(66) /= 0) then
            do J = type_id_start(66), type_id_stop(66)
               !---- Used for all species
               reaction_rates(J) = RATE_A(J)/SURFACE_SITE_DENSITY*UV_FLUX*1.0d8*exp(-2.0*actual_av)
               reaction_rates(J) = reaction_rates(J)/10.0D0

               !---- Specific cases
               !call photodesorption_special_cases(J,SUMLAY)

               !---- If there is more than MLAY on the grain surface, then we take into account that only
               !     the upper layers can photodesorb: this is done by assigning a reducing factor to the rate coefficient
               ! VW MARCH 2022 I DO NIT REMEMBER WHEN AND WHY THIS WAS REMOVED
               !        if(SUMLAY.GE.MLAY) reaction_rates(J) = reaction_rates(J) * MLAY / SUMLAY

               if (is_photodesorb == 0) reaction_rates(J) = 0.0D0

               ! Storing the evaporation rate for further computation (diffusion/reaction competition ?)
               EVAPORATION_RATES_TEMPO(reactant_1_idx(J)) = EVAPORATION_RATES(reactant_1_idx(J)) + reaction_rates(J)
               if (species_name(reactant_1_idx(J)) == YJH2) EVAPORATION_RATES_TEMPO_H2 = EVAPORATION_RATES_H2 + reaction_rates(J)

            end do
         end if

         !-------------------------------------------------------------
         !  (67) Photodesorption by CR generated UV
         !-------------------------------------------------------------

         if (type_id_start(67) /= 0) then
            do J = type_id_start(67), type_id_stop(67)
               !---- Used for all species

               ! The line below has been changed (cf exchanges
               ! (with Marin Chabot and Emmanuel Dartois)
               !reaction_rates(J) = RATE_A(J) / SURFACE_SITE_DENSITY * 1.d4 * UVCR

               reaction_rates(J) = RATE_A(J)/SURFACE_SITE_DENSITY*UVCR*1.0d3
               reaction_rates(J) = reaction_rates(J)/10.0D0

               !---- Specific cases
               !call photodesorption_special_cases(J,SUMLAY)

               !---- If there is more than MLAY on the grain surface, then we take into account that only
               !     the upper layers can photodesorb: this is done by assigning a reducing factor to the rate coefficient
               ! VW MARCH 2022 I DO NIT REMEMBER WHEN AND WHY THIS WAS REMOVED
               !if(SUMLAY.GE.MLAY) reaction_rates(J) = reaction_rates(J) * MLAY / SUMLAY

               if (is_photodesorb == 0) reaction_rates(J) = 0.0D0

               ! Storing the evaporation rate for further computation (diffusion/reaction competition ?)
               EVAPORATION_RATES_TEMPO(reactant_1_idx(J)) = EVAPORATION_RATES_TEMPO(reactant_1_idx(J)) + reaction_rates(J)
               if (species_name(reactant_1_idx(J)) == YJH2) EVAPORATION_RATES_TEMPO_H2 = EVAPORATION_RATES_H2 + 1.0D30*reaction_rates(J)

            end do
         end if

         !-------------------------------------------------------------
         !  (77) Sputtering of ices by cosmic-ray particles (Dartois & Chabot)
         !  Dans la fonction erf, on divise le nombre de couches par un paramètre qui dépend de la forme de la
         !  glace.
         !-------------------------------------------------------------

         if (type_id_start(77) /= 0) then
            do J = type_id_start(77), type_id_stop(77)
               !---- Used for all species
               !   if (SUMLAY.LE.1.D0) SUMLAY2 = 1.D0
               ! Parameters for water ices
               reaction_rates(J) = RATE_A(J)*(actual_zeta/3.0D-17)*3.63*(1 - exp(-(SUMLAY/3.25)**0.57))*PI*grain_radius**2/nb_sites_per_grain

               ! Parameters for CO2 ice
               !reaction_rates(J) = RATE_A(J)*(actual_zeta/3.D-17)*21.9*(1-EXP(-(SUMLAY/56.3)**0.6))*PI*grain_radius**2/nb_sites_per_grain

               !if (is_sputtering.eq.0) reaction_rates(J) = 0.D0
               ! Storing the evaporation rate for further computation (diffusion/reaction competition ?)
               EVAPORATION_RATES_TEMPO(reactant_1_idx(J)) = EVAPORATION_RATES_TEMPO(reactant_1_idx(J)) + reaction_rates(J)
               if (species_name(reactant_1_idx(J)) == YJH2) EVAPORATION_RATES_TEMPO_H2 = EVAPORATION_RATES_H2 + 1.0D30*reaction_rates(J)
            end do
         end if

         !-------------------------------------------------------------
         !  (17) Photodiss by Cosmic rays on grain surfaces (s-1)
         !-------------------------------------------------------------

         do J = type_id_start(17), type_id_stop(17)
            reaction_rates(J) = RATE_A(J)*actual_zeta*Y(INDH2)/0.5D0
         end do

         !-------------------------------------------------------------
         !  (18) Photodiss by Cosmic rays on grain surfaces (s-1)
         !-------------------------------------------------------------

         if (type_id_start(18) /= 0) then
            do J = type_id_start(18), type_id_stop(18)
               reaction_rates(J) = RATE_A(J)*actual_zeta*Y(INDH2)/0.5D0
            end do
         end if

         !-------------------------------------------------------------
         !  (88) Radiolysis by direct cosmic rays(s-1)
         !  Add by Tianyu Tu on 20th, Jan., 2025
         !-------------------------------------------------------------

         if (type_id_start(88) /= 0) then
            do J = type_id_start(88), type_id_stop(88)
               reaction_rates(J) = RATE_A(J)*actual_zeta !*Y(INDH2)
               if (is_radiolysis == 0) reaction_rates(J) = 0.0D0
            end do
         end if

         !-------------------------------------------------------------
         !  (87) Quenching of excited species(s-1)
         !  Add by Tianyu Tu on 20th, Jan., 2025
         !-------------------------------------------------------------
         if (type_id_start(87) /= 0) then
            do J = type_id_start(87), type_id_stop(87)
               reaction_rates(J) = RATE_A(J)*VIBRATION_FREQUENCY(reactant_1_idx(J)) !*1e6
               if (is_radiolysis == 0) reaction_rates(J) = 0.0D0
            end do
         end if

         !-------------------------------------------------------------
         !  (14) Grain surface reactions
         !-------------------------------------------------------------

         do J = type_id_start(14), type_id_stop(14)

            ! These are used to identify if the reactants are H or H2
            IMOD1 = 0 !FOR MODIFIED RATES
            IMOD2 = 0 !FOR MODIFIED RATES

            !!!!!
            ! Calculation of the reactant diffusion rates
            !!!!!

            ! --------- Thermal hopping diffusion method
            ! Computation of the diffusion rates of the two reactants
            DIFFUSION_RATE_1(J) = THERMAL_HOPING_RATE(reactant_1_idx(J))
            DIFFUSION_RATE_2(J) = THERMAL_HOPING_RATE(reactant_2_idx(J))

            ! --------- Check for JH,JH2
            if ((REACTION_COMPOUNDS_NAMES(1, J) == YJH) .or. (REACTION_COMPOUNDS_NAMES(1, J) == YKH)) IMOD1 = 1
            if ((REACTION_COMPOUNDS_NAMES(1, J) == YJH2) .or. (REACTION_COMPOUNDS_NAMES(1, J) == YKH2)) IMOD1 = 2
            !                   if (REACTION_COMPOUNDS_NAMES(1,J).EQ.YJO)  IMOD1=3
            if ((REACTION_COMPOUNDS_NAMES(2, J) == YJH) .or. (REACTION_COMPOUNDS_NAMES(2, J) == YKH)) IMOD2 = 1
            if ((REACTION_COMPOUNDS_NAMES(2, J) == YJH2) .or. (REACTION_COMPOUNDS_NAMES(2, J) == YKH2)) IMOD2 = 2
            !                  if (REACTION_COMPOUNDS_NAMES(2,J).EQ.YJO)  IMOD2=3

            ! --------- If one the reactants is H, H2 we compute the diffusion
            ! rate by quantum tunneling. There are possibly two methods. See Reboussin et
            ! al 2014 for explanations on the formula of quantum tunneling. The quantum tunneling
            ! rate is used if larger than the thermal hopping.
            if (IMOD1 + IMOD2 /= 0) then

               ! If GRAIN_TUNNELING_DIFFUSION is set to 1 in the parameters.in
               !  QM - Tunnelling for JH, JH2, KJ, KH2 only: use estimated width of
               ! lowest energy band (if it's faster than thermal)
               if (GRAIN_TUNNELING_DIFFUSION == 1) then
                  ! Computation of tunneling rate for reactant 1.
                  !TUNNELING_RATE_TYPE2 is computed in nautilus_main.f90
                  tunneling_rate = TUNNELING_RATE_TYPE_2(reactant_1_idx(J))/nb_sites_per_grain

                  ! If the first reactant is H or H2 and the tunneling rate is larger than the thermal
                  ! hopping rate then the diffusion rate is set to the tunneling rate
                  if ((IMOD1 /= 0) .and. (tunneling_rate > DIFFUSION_RATE_1(J))) DIFFUSION_RATE_1(J) = tunneling_rate

                  ! Computation of tunneling rate for reactant 2.
                  !TUNNELING_RATE_TYPE2 is computed in nautilus_main.f90
                  tunneling_rate = TUNNELING_RATE_TYPE_2(reactant_2_idx(J))/nb_sites_per_grain
                  ! If the second reactant is H or H2 and the tunneling rate is larger than the thermal
                  ! hopping rate then the diffusion rate is set to the tunneling rate
                  if ((IMOD2 /= 0) .and. (tunneling_rate > DIFFUSION_RATE_2(J))) DIFFUSION_RATE_2(J) = tunneling_rate

               end if

            end if

            ! If GRAIN_TUNNELING_DIFFUSION is set to 2 in the parameters.in
            ! QM - Tunnelling for all species - Done for J and K species
            if (GRAIN_TUNNELING_DIFFUSION == 2) then
               ! reactant 1
               tunneling_rate = TUNNELING_RATE_TYPE_2(reactant_1_idx(J))/nb_sites_per_grain
               if (tunneling_rate > DIFFUSION_RATE_1(J)) DIFFUSION_RATE_1(J) = tunneling_rate
               !reactant 2
               tunneling_rate = TUNNELING_RATE_TYPE_2(reactant_2_idx(J))/nb_sites_per_grain
               if (tunneling_rate > DIFFUSION_RATE_2(J)) DIFFUSION_RATE_2(J) = tunneling_rate
            end if

            !!!!
            ! Calculation of the surface activation barriers BARR
            ! The codes takes into account the quantum tunneling through the
            ! chemical energy barrier of surface reactions. See Hasegawa et al. 1992
            ! Do not confuse with the surface diffusion by quantum tunneling.
            !!!!

            BARR = 1.0d0

            ! Calculate activation energy barrier multiplier
            if (RATE_C(J) >= 1.0D-40) then
               ACTIV = RATE_C(J)/actual_dust_temp

               ! Choose fastest of classical or tunnelling though the chemical barrier
               if (ACTIV > SURF_REACT_PROBA(J)) ACTIV = SURF_REACT_PROBA(J)

               BARR = exp(-ACTIV)

               ! This barrier is modified if the competition between diffusion, reaction and
               ! evaporation is on. The parameter         is_reac_diff is defined in parameters.in.
               if (is_reac_diff == 1) then
                  prob_reac = max(VIBRATION_FREQUENCY(reactant_1_idx(J)), VIBRATION_FREQUENCY(reactant_2_idx(J)))* &
                              exp(-ACTIV)
                  prob_deso = EVAPORATION_RATES_TEMPO(reactant_1_idx(J)) + &
                              EVAPORATION_RATES_TEMPO(reactant_2_idx(J))
                  if (any(REACTION_COMPOUNDS_NAMES(:, j) (1:1) == 'K')) prob_deso = 0.0D+00
                  prob_diff = (DIFFUSION_RATE_1(J) + DIFFUSION_RATE_2(J))*nb_sites_per_grain

                  barr = prob_reac + prob_diff + prob_deso
                  barr = prob_reac/barr
               end if
            end if

            ! Sum of the diffusion rates of the two reactants
            DIFF = DIFFUSION_RATE_1(J) + DIFFUSION_RATE_2(J)

            ! Final Rate coefficient of the surface reactions
            reaction_rates(J) = RATE_A(J)*branching_ratio(J)*BARR*DIFF*GTODN/actual_gas_density

            ! Some modification of the rate probably from M. Ruaud
            ! If the number of mantle layer is > 1, we consider that t(diff) (the time required by a species to
            ! scan the entire grain sites) is given by the Number of sites on a layer time the number of layer time t(hop)
            if (any(REACTION_COMPOUNDS_NAMES(:, j) (1:1) == "K") .and. sumlaymant > 1.0d0) then
               reaction_rates(J) = reaction_rates(J)/sumlaymant
            end if

            ! H2 formation by LH mechanism is turned off when the ad hoc formation of H2 is activated
            ! IS_H2_ADHOC_FORM is set in parameters.in
            if ((reaction_compounds_names(1, J) == YJH) .and. (reaction_compounds_names(2, J) == YJH)) then
               if (IS_H2_ADHOC_FORM == 1) reaction_rates(J) = 0.0D+00
            end if

            ! "Encounter desorption" process for JH2 (Hincelin et al. 2014,A&A)
            ! The reaction JH2+JH2->JH2+H2 must be in the grain_reactions.in file to be accounted
            ! in practice the dominant processes are really the thermal hoping and thermal desorption of H2.
            if ((reaction_compounds_names(1, J) == YJH2) .and. (reaction_compounds_names(2, J) == YJH2)) then
               PROBH2H2 = EVAPORATION_RATES_TEMPO_H2/(VIBRATION_FREQUENCY(reactant_1_idx(J))*exp(-diff_binding_ratio_surf*ED_H2/ &
                                                                                                 actual_dust_temp)/nb_sites_per_grain + EVAPORATION_RATES_TEMPO_H2)
               reaction_rates(J) = reaction_rates(J)*PROBH2H2
            end if

            ! Changing the branching ratio my multiplying the original one by EVFRAC
            if (is_chem_des == 0) reaction_rates(J) = reaction_rates(J)*EVFRAC_0(J)
            if (is_chem_des == 1) reaction_rates(J) = reaction_rates(J)*EVFRAC_CD1(J)
            if ((is_chem_des == 2) .and. (SUMLAY <= 4.0D0)) reaction_rates(J) = reaction_rates(J)*EVFRAC_CD2_bare(J)
            if ((is_chem_des == 2) .and. (SUMLAY > 4.0D0)) reaction_rates(J) = reaction_rates(J)*EVFRAC_CD2_water(J)
            if ((is_chem_des == 3)) reaction_rates(J) = reaction_rates(J)*EVFRAC_CD3(J)

         end do

         !-------------------------------------------------------------
         !  (19-20) Photodissociations by UV photons on grain surfaces
         !   - 19 : Photodissociations by UV photons on grain surfaces
         !   - 20 : Photodissociations by UV photons on grain surfaces
         !          (when the gas-phase equivalent of the product is an
         !          ion)
         !-------------------------------------------------------------

         if (type_id_stop(20) /= 0) then
            do J = type_id_start(19), type_id_stop(20)
               reaction_rates(J) = RATE_A(J)*exp(-RATE_C(J)*actual_av)*UV_FLUX
            end do
         end if

         !-------------------------------------------------------------
         !  (30) Direct formation process with the incoming atom/molecule:
         !       Eley-Rideal process
         !-------------------------------------------------------------

         if (type_id_stop(30) /= 0) then
            do J = type_id_start(30), type_id_stop(30)
               if (ab_surf <= ab_lay) then
                  reaction_rates(J) = RATE_A(J)*branching_ratio(J)*ACC_RATES_PREFACTOR(reactant_1_idx(J))*TSQ/GTODN/ab_lay
               else
                  reaction_rates(J) = RATE_A(J)*branching_ratio(J)*ACC_RATES_PREFACTOR(reactant_1_idx(J))*TSQ/GTODN/ab_surf
               end if

               if (is_er_cir == 0) reaction_rates(J) = 0.0d+00
            end do

         end if

         !-------------------------------------------------------------
         !  (89) Non-diffive chemistry
         !
         ! is_nondiffusive_chem == 2 from Shingledecker et al. (2019)
         ! This formula is similar to the diffuve one just without
         ! the terms of diffusion.
         ! The process was mostly designed for excited species produced by
         ! radiolysis but it is not obvious how it is being used the models.
         !  Add by Tianyu Tu on 20th, Jan., 2025
         !  Modified on March 20th to take into account the dilution rather
         !  than just the number of sites on grains
         !-------------------------------------------------------------
         if ((type_id_start(89) /= 0) .and. (is_nondiffusive_chem == 2)) then
            do J = type_id_start(89), type_id_stop(89)
               !        reaction_rates(J)=RATE_A(J) * (VIBRATION_FREQUENCY(reactant_1_idx(J)) + &
               !                                 VIBRATION_FREQUENCY(reactant_2_idx(J))) / &
               !                    (nb_sites_per_grain * actual_gas_density / GTODN) * exp(- RATE_C(J) / actual_dust_temp )

               if (REACTION_COMPOUNDS_NAMES(1, j) (1:1) == 'J') reaction_rates(J) = RATE_A(J)*(VIBRATION_FREQUENCY(reactant_1_idx(J)) + &
                                                                                               VIBRATION_FREQUENCY(reactant_2_idx(J)))/(max(nb_sites_per_grain/GTODN, ab_surf)*actual_gas_density)* &
                                                                                    exp(-RATE_C(J)/actual_dust_temp)
               if (REACTION_COMPOUNDS_NAMES(1, j) (1:1) == 'K') reaction_rates(J) = RATE_A(J)*(VIBRATION_FREQUENCY(reactant_1_idx(J)) + &
                                                                                               VIBRATION_FREQUENCY(reactant_2_idx(J)))/(max(nb_sites_per_grain/GTODN, ab_mant)*actual_gas_density)* &
                                                                                    exp(-RATE_C(J)/actual_dust_temp)

               ! reaction_rates(J) = RATE_A(J)*(VIBRATION_FREQUENCY(reactant_1_idx(J)) + VIBRATION_FREQUENCY(reactant_2_idx(J)))/ &
               !                     (max(nb_sites_per_grain/GTODN, ab_mant)*actual_gas_density)*exp(-RATE_C(J)/actual_dust_temp)
            end do
         end if

         !-------------------------------------------------------------
         !  (90) Non-diffusive chemistry
         !
         ! is_nondiffusive_chem == 1 Formalism from Jin & Garrod 2020
         ! We duplicate the computation of the probability reaction for reactions with
         ! activation barriers. Although there is no diffusion in this process, we still
         ! compute the diffusion rates depending on the setting of parameters.in to
         ! compute the rates.
         ! The formalism here is very complicated and necessitated the change of the
         ! jacobian. There is no computation of rate coefficients in the same
         ! format as for the other processes.
         !-------------------------------------------------------------

         if ((type_id_stop(90) /= 0) .and. (is_nondiffusive_chem == 1)) then
            do J = type_id_start(90), type_id_stop(90)
               ! These are used to identify if the reactants are H or H2
               IMOD1 = 0 !FOR MODIFIED RATES
               IMOD2 = 0 !FOR MODIFIED RATES

               !!!!!
               ! Calculation of the reactant diffusion rates
               !!!!!

               ! --------- Thermal hopping diffusion method
               ! Computation of the diffusion rates of the two reactants
               DIFFUSION_RATE_1(J) = THERMAL_HOPING_RATE(reactant_1_idx(J))
               DIFFUSION_RATE_2(J) = THERMAL_HOPING_RATE(reactant_2_idx(J))

               ! --------- Check for JH,JH2
               if ((REACTION_COMPOUNDS_NAMES(1, J) == YJH) .or. (REACTION_COMPOUNDS_NAMES(1, J) == YKH)) IMOD1 = 1
               if ((REACTION_COMPOUNDS_NAMES(1, J) == YJH2) .or. (REACTION_COMPOUNDS_NAMES(1, J) == YKH2)) IMOD1 = 2
               !                   if (REACTION_COMPOUNDS_NAMES(1,J).EQ.YJO)  IMOD1=3
               if ((REACTION_COMPOUNDS_NAMES(2, J) == YJH) .or. (REACTION_COMPOUNDS_NAMES(2, J) == YKH)) IMOD2 = 1
               if ((REACTION_COMPOUNDS_NAMES(2, J) == YJH2) .or. (REACTION_COMPOUNDS_NAMES(2, J) == YKH2)) IMOD2 = 2
               !                  if (REACTION_COMPOUNDS_NAMES(2,J).EQ.YJO)  IMOD2=3

               ! --------- If one the reactants is H, H2 we compute the diffusion
               ! rate by quantum tunneling. There are possibly two methods. See Reboussin et
               ! al 2014 for explanations on the formula of quantum tunneling. The quantum tunneling
               ! rate is used if larger than the thermal hopping.
               if (IMOD1 + IMOD2 /= 0) then

                  ! If GRAIN_TUNNELING_DIFFUSION is set to 1 in the parameters.in
                  !  QM - Tunnelling for JH, JH2, KJ, KH2 only: use estimated width of
                  ! lowest energy band (if it's faster than thermal)
                  if (GRAIN_TUNNELING_DIFFUSION == 1) then
                     ! Computation of tunneling rate for reactant 1.
                     !TUNNELING_RATE_TYPE2 is computed in nautilus_main.f90
                     tunneling_rate = TUNNELING_RATE_TYPE_2(reactant_1_idx(J))/nb_sites_per_grain

                     ! If the first reactant is H or H2 and the tunneling rate is larger than the thermal
                     ! hopping rate then the diffusion rate is set to the tunneling rate
                     if ((IMOD1 /= 0) .and. (tunneling_rate > DIFFUSION_RATE_1(J))) DIFFUSION_RATE_1(J) = tunneling_rate

                     ! Computation of tunneling rate for reactant 2.
                     !TUNNELING_RATE_TYPE2 is computed in nautilus_main.f90
                     tunneling_rate = TUNNELING_RATE_TYPE_2(reactant_2_idx(J))/nb_sites_per_grain
                     ! If the second reactant is H or H2 and the tunneling rate is larger than the thermal
                     ! hopping rate then the diffusion rate is set to the tunneling rate
                     if ((IMOD2 /= 0) .and. (tunneling_rate > DIFFUSION_RATE_2(J))) DIFFUSION_RATE_2(J) = tunneling_rate

                  end if

               end if

               ! If GRAIN_TUNNELING_DIFFUSION is set to 2 in the parameters.in
               ! QM - Tunnelling for all species - Done for J and K species
               if (GRAIN_TUNNELING_DIFFUSION == 2) then
                  ! reactant 1
                  tunneling_rate = TUNNELING_RATE_TYPE_2(reactant_1_idx(J))/nb_sites_per_grain
                  if (tunneling_rate > DIFFUSION_RATE_1(J)) DIFFUSION_RATE_1(J) = tunneling_rate
                  !reactant 2
                  tunneling_rate = TUNNELING_RATE_TYPE_2(reactant_2_idx(J))/nb_sites_per_grain
                  if (tunneling_rate > DIFFUSION_RATE_2(J)) DIFFUSION_RATE_2(J) = tunneling_rate
               end if

               ! Setting initial values for the case there is no activation barrier
               BARR = 1.0d0
               ACTIV = 0.0D0

               ! Calculate activation energy barrier multiplier to take into account the competition
               ! reactions/diffusion/evaporation
               if (RATE_C(J) >= 1.0D-40) then ! If the activation barrier is not zero
                  ACTIV = RATE_C(J)/actual_dust_temp

                  ! Choose fastest of classical or tunnelling though the chemical barrier. SURF_REACT_PROBA is computed in
                  ! nautilus_main
                  if (ACTIV > SURF_REACT_PROBA(J)) ACTIV = SURF_REACT_PROBA(J)

                  BARR = exp(-ACTIV)

                  ! This barrier is modified if the competition between diffusion, reaction and
                  ! evaporation is on. The parameter is_reac_diff is defined in parameters.in.
                  if (is_reac_diff == 1) then
                     prob_reac = max(VIBRATION_FREQUENCY(reactant_1_idx(J)), VIBRATION_FREQUENCY(reactant_2_idx(J)))*exp(-ACTIV)
                     prob_deso = EVAPORATION_RATES_TEMPO(reactant_1_idx(J)) + EVAPORATION_RATES_TEMPO(reactant_2_idx(J))
                     ! If the reactants are in the mantle, the probability of desorption is set to zero. PROBABLY SHOULD BE CHANGED BECAUSE
                     ! WE HAVE THE SPUTTERING THAT CAN DESORB THESE SPECIIES
                     if (any(REACTION_COMPOUNDS_NAMES(:, j) (1:1) == 'K')) prob_deso = 0.0D+00
                     ! Here the probability of diffusion is only the nu*exp(-Eb/T) while in DIFFUSION_RATE this term is divided by
                     ! nb_sites_per_grain so we multiply it here.
                     prob_diff = (DIFFUSION_RATE_1(J) + DIFFUSION_RATE_2(J))*nb_sites_per_grain

                     barr = prob_reac + prob_diff + prob_deso
                     barr = prob_reac/barr
                  end if
               end if

               barr_nodiff(J) = RATE_A(J)*branching_ratio(J)*barr

               if (REACTION_COMPOUNDS_NAMES(1, j) (1:1) == 'J') barr_nodiff(J) = barr_nodiff(J)/max(nb_sites_per_grain/GTODN, ab_surf)
               if (REACTION_COMPOUNDS_NAMES(1, j) (1:1) == 'K') barr_nodiff(J) = barr_nodiff(J)/max(nb_sites_per_grain/GTODN, ab_mant)

               tAB_nodiff(J) = 1.0D0/(max(VIBRATION_FREQUENCY(reactant_1_idx(J)), VIBRATION_FREQUENCY(reactant_2_idx(J)))* &
                                      exp(-ACTIV) + (DIFFUSION_RATE_1(J) + DIFFUSION_RATE_2(J))*nb_sites_per_grain)
            end do
         end if
      end if
      ! Continually time-dependent gas phase rates============================
      ! H2 formation
      ! branching_ratio(1) and branching_ratio(2) are zero if IS_GRAIN_REACTIONS=1
      ! cf GRAINRATE
      ! VW Fev 2012 - this process has been removed
      !      do j=type_id_start(0),type_id_stop(0)
      !      if ((REACTION_COMPOUNDS_NAMES(1,J).eq.YH).and.(REACTION_COMPOUNDS_NAMES(2,j).eq.YH)) then
      !      reaction_rates(j)=branching_ratio(j)*A(j)*(T300**B(j))*GTODN/actual_gas_density/Y(reactant_1_idx(j))
      !      endif
      !      enddo

      ! if rate acoefficients are too small, put them to 0
      where (reaction_rates < MINIMUM_RATE_COEFFICIENT) reaction_rates = MINIMUM_RATE_COEFFICIENT

      !do j=1,nb_reactions
      !write(*,*) REACTION_COMPOUNDS_NAMES(1:MAX_COMPOUNDS,j), reaction_rates(j)
      !enddo
      !stop

      return
   end subroutine set_dependant_rates

   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   !> @author
   !> Valentine Wakelam
   !
   !> @date 2012
   !
   ! DESCRIPTION:
   !> @brief Set Reactions coefficient formally dependent on the abundances Y.
   !! Grain surface reactions, self shielding, etc...
   !
   ! EVAPORATION_RATES_TEMPO was created because this subroutine is called several times
   ! during the run of one model
   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   subroutine set_dependant_rates_3phase(Y)

      use global_variables

      real(double_precision), intent(in), dimension(nb_species) :: Y !< [in] abundances (relative to H) [number ratio]

      real(double_precision) :: ab_surf !< Sum of all abundances on grain surface
      real(double_precision) :: ab_mant !< Sum of all abundances on grain mantle
      !  real(double_precision) :: ab_lay  !< Abundance in 1 layer

      real(double_precision) :: sumlaysurf
      real(double_precision) :: sumlaymant

      real(double_precision) :: rate_tot_tmp1, rate_tot_tmp2

      real(double_precision) :: alpha_3_phase
      real(double_precision) :: rate_tot_mant_surf, rate_tot_surf_mant, rate_mant_to_surf, rate_surf_to_mant
      integer :: j

      ab_surf = 0.0d0
      ab_mant = 0.0d0
      do J = nb_gaseous_species + 1, nb_species
         if (species_name(j) (1:1) == "J") ab_surf = ab_surf + Y(j)
         if (species_name(j) (1:1) == "K") ab_mant = ab_mant + Y(j)
      end do

      sumlaysurf = ab_surf*GTODN/nb_sites_per_grain
      sumlaymant = ab_mant*GTODN/nb_sites_per_grain

      !-------------------------------------------------------------
      !  (40-41) 3 phase model
      !          - 40 : Surface to Mantle
      !          - 41 : Mantle to Surface
      !  The mantle to surface reactions need to be calculated first
      !  for the swapping rates
      !-------------------------------------------------------------

      if ((type_id_start(40) /= 0) .and. (type_id_start(41) /= 0)) then

         rate_tot_mant_surf = 0.0d0
         rate_tot_surf_mant = 0.0d0

         rate_tot_tmp1 = 0.0d0
         rate_tot_tmp2 = 0.0d0

         ! Mantle to Surface
         do J = type_id_start(41), type_id_stop(41)

            ! From Garrod & Pauly 2011
            alpha_3_phase = ab_mant/ab_surf
            if (alpha_3_phase >= 1.0d0) alpha_3_phase = 1.0d0

            reaction_rates(j) = -alpha_3_phase*rate_tot_des/ab_mant

            ! The swapping rates are added to the rate here
            if (y(reactant_1_idx(J)) > 1.0d-99) then
               rate_mant_to_surf = y(reactant_1_idx(J))*THERMAL_HOPING_RATE(reactant_1_idx(J))
               ! --- Based on Garrod 2013 (I don't really understande the multiplicative factor sumlaysurf here...)
               !if(sumlaysurf.le.sumlaymant) rate_mant_to_surf = rate_mant_to_surf * sumlaysurf / sumlaymant
               if (sumlaymant >= 1.0d0) rate_mant_to_surf = rate_mant_to_surf/sumlaymant

               rate_tot_mant_surf = rate_tot_mant_surf + rate_mant_to_surf
               rate_mant_to_surf = rate_mant_to_surf/y(reactant_1_idx(J))
            else
               rate_mant_to_surf = 0.0d0
            end if

            reaction_rates(j) = reaction_rates(j) + rate_mant_to_surf

            if (is_3_phase == 0) reaction_rates(j) = MINIMUM_RATE_COEFFICIENT

            rate_tot_tmp2 = rate_tot_tmp2 + reaction_rates(j)*y(reactant_1_idx(j))

         end do

         ! Surface to Mantle
         do J = type_id_start(40), type_id_stop(40)

            alpha_3_phase = ab_surf*GTODN/nb_sites_per_grain
            alpha_3_phase = alpha_3_phase/nb_active_lay

            reaction_rates(j) = alpha_3_phase*rate_tot_acc/ab_surf

            ! The swapping rates are added to the rate here
            if (y(reactant_1_idx(J)) > 1.0d-99) then
               rate_surf_to_mant = y(reactant_1_idx(J))*rate_tot_mant_surf/ab_surf
               rate_tot_surf_mant = rate_tot_surf_mant + rate_surf_to_mant
               rate_surf_to_mant = rate_surf_to_mant/y(reactant_1_idx(J))
            else
               rate_surf_to_mant = 0.0d0
            end if

            reaction_rates(j) = reaction_rates(j) + rate_surf_to_mant

            if (is_3_phase == 0) reaction_rates(j) = MINIMUM_RATE_COEFFICIENT

            rate_tot_tmp1 = rate_tot_tmp1 + reaction_rates(j)*y(reactant_1_idx(j))

         end do
         !PRINT*, "Acc/Des  ", rate_tot_tmp1/rate_tot_tmp2, rate_tot_acc/rate_tot_des, sumlaysurf
      end if

      where (reaction_rates < MINIMUM_RATE_COEFFICIENT) reaction_rates = MINIMUM_RATE_COEFFICIENT

      return
   end subroutine set_dependant_rates_3phase

   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   !> @author
   !> Maxime Ruaud
   !
   !> @date 2014
   !
   ! DESCRIPTION:
   !> @brief Treat special cases of photodesorption such as CO2, CO, H2O, CH3OH and N2
   !!\n Data from Oberg et al. 2009:
   !!\n      a - A&A, 496, 281-293
   !!\n      b - ApJ, 693, 1209-1218
   !!\n      c - A&A, 504, 891-913
   !
   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   subroutine photodesorption_special_cases(J, SUMLAY)

      use global_variables

      ! Inputs
      integer, intent(in) :: J !<[in] index of a given reaction
      real(double_precision), intent(in) :: SUMLAY !<[in] TODO description/units ???

      ! Locals
      real(double_precision) :: LTD
      real(double_precision) :: fH2O
      character(len=11) :: reactant1, product1, product2 !< species names for first reactant, and first and second products of a given reaction

      reactant1 = REACTION_COMPOUNDS_NAMES(1, J)
      product1 = REACTION_COMPOUNDS_NAMES(MAX_REACTANTS + 1, J)
      product2 = REACTION_COMPOUNDS_NAMES(MAX_REACTANTS + 2, J)

      ! TODO are extra spaces in names really necessary? Test that.
      !------ Photodesorption of CO2: photodesorbs as either CO2 or CO
      if (actual_dust_temp <= 3.5E+01) then
         if (product1 == 'CO2        ') then
            reaction_rates(J) = reaction_rates(J)*1.2E-03*(1.0d0 - exp(-SUMLAY/2.9E+00))/RATE_A(J)
         end if
         if ((product1 == 'CO         ' .and. product2 == 'O          ') .or. &
             (product1 == 'O          ' .and. product2 == 'CO         ')) then
            reaction_rates(J) = reaction_rates(J)*1.1E-03*(1.0d0 - exp(-SUMLAY/4.6E+00))/RATE_A(J)
         end if
      else if (actual_dust_temp > 3.5E+01) then
         if (product1 == 'CO2        ') then
            reaction_rates(J) = reaction_rates(J)*2.2E-03*(1.0d0 - exp(-SUMLAY/5.8E+00))/RATE_A(J)
         end if
         if ((product1 == 'CO         ' .and. product2 == 'O          ') .or. &
             (product1 == 'O          ' .and. product2 == 'CO         ')) then
            reaction_rates(J) = reaction_rates(J)*2.2E-04*SUMLAY/RATE_A(J)
         end if
      end if
      !------ Photodesorption of CO
      if (reactant1 == 'JCO        ' .and. product1 == 'CO         ') then
         reaction_rates(J) = reaction_rates(J)*(2.7E-03 - 1.7E-04*(actual_dust_temp - 15E+00))/RATE_A(J)
      end if
      !------ Photodesorption of N2
      if (reactant1 == 'JN2        ' .and. product1 == 'N2         ') then
         reaction_rates(J) = reaction_rates(J)*4.0E-04/RATE_A(J)
      end if
      !------ Photodesorption of CH3OH
      if (reactant1 == 'JCH3OH     ' .and. product1 == 'CH3OH      ') then
         reaction_rates(J) = reaction_rates(J)*2.1E-03/RATE_A(J)
      end if
      !------ Photodesorption of H2O
      if (reactant1 == 'JH2O       ') then
         LTD = 6.0E-01 + 2.4E-02*actual_dust_temp
         fH2O = 4.2E-01 + 2.0E-03*actual_dust_temp
         reaction_rates(J) = reaction_rates(J)*1.0E-03*(1.3E+00 + 3.2E-02*actual_dust_temp) &
                            & *(1.0d0 - exp(-SUMLAY/LTD))*fH2O/RATE_A(J)
         if ((product1 == 'OH         ' .and. product2 == 'H          ') .or. &
             (product1 == 'H          ' .and. product2 == 'OH         ')) then
            reaction_rates(J) = reaction_rates(J)*(1.0E+00 - fH2O)/fH2O
         end if
      end if

   end subroutine photodesorption_special_cases

   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   !> @author
   !> Maxime Ruaud
   !
   !> @date 2014
   !
   ! DESCRIPTION:
   !> @brief Treat H and H2 sticking coefficient from Chaabouni et al. 2012
   !!\n url: http://cdsads.u-strasbg.fr/abs/2012A%26A...538A.128C
   !!\n A smooth transition between bare grains and ices is computed
   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   subroutine sticking_special_cases(J, SUMLAY)

      use global_variables

      ! Inputs
      integer, intent(in) :: J !<[in] index of a given reaction
      real(double_precision), intent(in) :: SUMLAY

      ! Local
      real(double_precision) :: cond
      real(double_precision) :: stick, stick_ice, stick_bare

      cond = PI*grain_radius*grain_radius*sqrt(8.0d0*K_B/PI/AMU)

      if (species_name(reactant_1_idx(J)) == YH) then
         stick_bare = (1.0d+00 + 2.5d+00*actual_gas_temp/25.0d+00)/ &
                      (1.0d+00 + actual_gas_temp/25.0d+00)**2.5d+00
         stick_ice = (1.0d+00 + 2.5d+00*actual_gas_temp/52.0d+00)/ &
                     (1.0d+00 + actual_gas_temp/52.0d+00)**2.5d+00
      end if

      if (species_name(reactant_1_idx(J)) == YH2) then
         stick_bare = 0.95d+00*(1.0d+00 + 2.5d+00*actual_gas_temp/56.0d+00)/ &
                      (1.0d+00 + actual_gas_temp/56.0d+00)**2.5d+00
         stick_ice = 0.76d+00*(1.0d+00 + 2.5d+00*actual_gas_temp/87.0d+00)/ &
                     (1.0d+00 + actual_gas_temp/87.0d+00)**2.5d+00
      end if

      ! When the grain coverage is less than 1 ML we use the "silicates" expression and slowely tends to the "ASW ice" expression
      if (sumlay <= 1.0d+00) then
         stick = (1.0d+00 - sumlay)*stick_bare + sumlay*stick_ice
      else
         ! When the grain coverage is more than 1 ML we use the "ASW ice" expression
         stick = stick_ice
      end if

      ACC_RATES_PREFACTOR(reactant_1_idx(J)) = COND*STICK/sqrt(SPECIES_MASS(reactant_1_idx(J)))

   end subroutine sticking_special_cases

end module ode_solver
