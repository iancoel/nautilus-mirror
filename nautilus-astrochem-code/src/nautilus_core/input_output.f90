!******************************************************************************
! MODULE: input_output
!******************************************************************************
!
! DESCRIPTION:
!> @brief Module that contains all the routines linked to reading
!! or writing parameters files. \n\n
!!
!! Input files tends to be named *.in
!! Output files tends to be named *.out
!! Temporary files that are overwritten at each timestep are named *.tmp
!
!******************************************************************************

module input_output
   implicit none(type, external)

   public
contains

!%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
!> @author
!> Franck Hersant
!
!> @date 2000
!
! DESCRIPTION:
!> @brief Read all reactions both for gas phase and grain surface and order them
! by ITYPE
! TODO: explain the reordering process
!
!%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   subroutine read_reactions()
      use, intrinsic :: iso_fortran_env
      use global_variables

! Locals
      integer :: i, k, j, jk

      character(len=:), allocatable :: filename !< name of the file to be read
      character(len=200) :: line
      character(len=1), parameter :: comment_character = '!' !< character that will indicate that the rest of the line is a comment
      integer :: comment_position !< the index of the comment character on the line. if zero, there is none on the current string
      integer :: err !< to store the state of a read instruction

      logical :: isDefined

! Variables for the unordered reaction file
      character(len=11), dimension(MAX_COMPOUNDS, nb_gas_phase_reactions) :: SYMBOLUO1
      real(double_precision), dimension(nb_gas_phase_reactions) :: AUO1, BUO1, CUO1, DUO1
      integer, dimension(nb_gas_phase_reactions) :: itypeUO1, Tmin1, Tmax1, FORMULA1, NUM1

      character(len=11), dimension(MAX_COMPOUNDS, nb_surface_reactions) :: SYMBOLUO2
      real(double_precision), dimension(nb_surface_reactions) :: AUO2, BUO2, CUO2, DUO2
      integer, dimension(nb_surface_reactions) :: itypeUO2, Tmin2, Tmax2, FORMULA2, NUM2

      character(len=11), dimension(MAX_COMPOUNDS, nb_reactions) :: SYMBOLUO
      real(double_precision), dimension(nb_reactions) :: AUO, BUO, CUO, DUO
      integer, dimension(nb_reactions) :: itypeUO, TminUO, TmaxUO, FORMULAUO, NUMUO

      character(len=80) :: line_format !< format of one line of gas_reaction.in or grain_reaction.in
      integer :: nb_col

      ! By default: 3 rates column
      nb_col = 3
      if (behavior_flags%enable_rate_d .eqv. .true.) nb_col = 4 ! Flags enable 4 columns format

      ! Definition of the line format, common to gas_reaction.in and grain_reaction.in
      write (line_format, '(a,i0,a,i0,a,i0,a)') '(', MAX_REACTANTS, 'A11,1x,', MAX_PRODUCTS, 'A11,', nb_col, 'D11.3,23x,I3,2i7,i3,i6)'

      ! Reading list of reaction for gas phase
      filename = network_filenames%gas_reactions
      inquire (file=filename, exist=isDefined)
      if (isDefined) then

         open (10, file=filename, status='old')

         j = 0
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
               j = j + 1
               if (behavior_flags%enable_rate_d .eqv. .true.) then
                  read (line, line_format) (SYMBOLUO1(I, J), I=1, MAX_COMPOUNDS), AUO1(J), BUO1(J), CUO1(J), DUO1(J), &
                     ITYPEUO1(J), Tmin1(j), Tmax1(j), FORMULA1(J), NUM1(J)
               else
                  read (line, line_format) (SYMBOLUO1(I, J), I=1, MAX_COMPOUNDS), AUO1(J), BUO1(J), CUO1(J), &
                     ITYPEUO1(J), Tmin1(j), Tmax1(j), FORMULA1(J), NUM1(J)
               end if

            end if
         end do
         close (10)

      else
         write (Error_unit, *) 'Error: The file ', trim(filename), ' does not exist.'
         call exit(1)
      end if

! Reading list of reaction for grains
      filename = network_filenames%grain_reactions
      inquire (file=filename, exist=isDefined)
      if (isDefined) then

         open (10, file=filename, status='old')

         j = 0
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
               j = j + 1

               if (behavior_flags%enable_rate_d .eqv. .true.) then
                  read (line, line_format) (SYMBOLUO2(I, J), I=1, MAX_COMPOUNDS), AUO2(J), BUO2(J), CUO2(J), DUO2(J), &
                     ITYPEUO2(J), Tmin2(j), Tmax2(j), FORMULA2(J), NUM2(J)
               else
                  read (line, line_format) (SYMBOLUO2(I, J), I=1, MAX_COMPOUNDS), AUO2(J), BUO2(J), CUO2(J), &
                     ITYPEUO2(J), Tmin2(j), Tmax2(j), FORMULA2(J), NUM2(J)
               end if

            end if
         end do
         close (10)

      else
         write (Error_unit, *) 'Error: The file ', trim(filename), ' does not exist.'
         call exit(1)
      end if

! putting everything back into the big tables
      do I = 1, nb_gas_phase_reactions
         do k = 1, MAX_COMPOUNDS
            SYMBOLUO(k, I) = SYMBOLUO1(k, I)
         end do
         AUO(I) = AUO1(I)
         BUO(I) = BUO1(I)
         CUO(I) = CUO1(I)
         if (behavior_flags%enable_rate_d .eqv. .true.) DUO(I) = DUO1(I)
         ITYPEUO(I) = ITYPEUO1(I)
         TminUO(I) = Tmin1(I)
         TmaxUO(I) = Tmax1(I)
         FORMULAUO(I) = FORMULA1(I)
         NUMUO(I) = NUM1(I)
      end do

      do I = 1, nb_surface_reactions
         do k = 1, MAX_COMPOUNDS
            SYMBOLUO(k, nb_gas_phase_reactions + I) = SYMBOLUO2(k, I)
         end do
         AUO(nb_gas_phase_reactions + I) = AUO2(I)
         BUO(nb_gas_phase_reactions + I) = BUO2(I)
         CUO(nb_gas_phase_reactions + I) = CUO2(I)
         if (behavior_flags%enable_rate_d .eqv. .true.) DUO(nb_gas_phase_reactions + I) = DUO2(I)
         ITYPEUO(nb_gas_phase_reactions + I) = ITYPEUO2(I)
         TminUO(nb_gas_phase_reactions + I) = Tmin2(I)
         TmaxUO(nb_gas_phase_reactions + I) = Tmax2(I)
         FORMULAUO(nb_gas_phase_reactions + I) = FORMULA2(I)
         NUMUO(nb_gas_phase_reactions + I) = NUM2(I)
      end do

! Reorder reaction file entries with ITYPE
      jk = 1
      do i = 0, MAX_NUMBER_REACTION_TYPE
         do j = 1, nb_reactions
            if (itypeuo(j) == i) then
               REACTION_COMPOUNDS_NAMES(:, jk) = SYMBOLUO(:, j)
               RATE_A(jk) = AUO(j)
               RATE_B(jk) = BUO(j)
               RATE_C(jk) = CUO(j)
               if (behavior_flags%enable_rate_d .eqv. .true.) RATE_D(jk) = DUO(j)
               REACTION_TYPE(jk) = itypeuo(j)
               REACTION_TMIN(jk) = dble(TminUO(j))
               REACTION_TMAX(jk) = dble(TmaxUO(j))
               RATE_FORMULA(jk) = FORMULAUO(J)
               REACTION_ID(jk) = NUMUO(j)
               jk = jk + 1
            end if
         end do
      end do

      if (jk /= nb_reactions + 1) then
         write (Error_unit, *) 'Some reaction was not found by the reorder process'
         write (Error_unit, *) jk, '=/', nb_reactions + 1
         call exit(4)
      end if

!       replace the species names by blanks for non chemical species
      do j = 1, nb_reactions - 1
         do i = 1, MAX_COMPOUNDS
            select case (REACTION_COMPOUNDS_NAMES(i, j))
            case ('CR', 'CRP', 'Photon')
               REACTION_COMPOUNDS_NAMES(i, j) = '           '
            case default
            end select
         end do

      end do

      return
   end subroutine read_reactions

!%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
!> @author
!> Christophe Cossou
!
!> @date 2014
!
! DESCRIPTION:
!> @brief Read all species information from gas_species.in and grain_species.in
!! files.
!
!%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   subroutine read_species()
      use, intrinsic :: iso_fortran_env

      use global_variables

! Locals
      integer :: i, k

      character(len=:), allocatable :: filename !< name of the file to be read
      character(len=80) :: line
      character(len=1), parameter :: comment_character = '!' !< character that will indicate that the rest of the line is a comment
      integer :: comment_position !< the index of the comment character on the line. if zero, there is none on the current string
      integer :: err !< to store the state of a read instruction

      logical :: isDefined

! Variables for the unordered reaction file
      character(len=11), dimension(nb_species_for_gas) :: gas_species_label
      integer, dimension(nb_species_for_gas) :: ICG1
      integer, dimension(NB_PRIME_ELEMENTS, nb_species_for_gas) :: gas_species_composition

      character(len=11), dimension(nb_species_for_grain) :: surface_species_label
      integer, dimension(nb_species_for_grain) :: ICG2
      integer, dimension(NB_PRIME_ELEMENTS, nb_species_for_grain) :: grain_species_composition
      character(len=80) :: line_format

      ! Manage dynamic number of prime elements
      write (line_format, '(a,i0,a)') '(A11,i3,', NB_PRIME_ELEMENTS, '(I3))'

      ! Reading list of species for gas phase
      filename = network_filenames%gas_species
      inquire (file=filename, exist=isDefined)
      if (isDefined) then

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
               read (line, line_format) gas_species_label(I), ICG1(I), (gas_species_composition(K, I), K=1, NB_PRIME_ELEMENTS)

            end if
         end do
         close (10)

      else
         write (Error_unit, *) 'Error: The file ', trim(filename), ' does not exist.'
         call exit(1)
      end if

! Reading list of species for grain surface
      filename = network_filenames%grain_species
      inquire (file=filename, exist=isDefined)
      if (isDefined) then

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
               read (line, line_format) surface_species_label(I), ICG2(I), &
                  (grain_species_composition(K, I), K=1, NB_PRIME_ELEMENTS)

            end if
         end do
         close (10)

      else
         write (Error_unit, *) 'Error: The file ', trim(filename), ' does not exist.'
         call exit(1)
      end if

! putting everything back into the big tables
      do I = 1, nb_species_for_gas
         species_name(I) = gas_species_label(I)
         SPECIES_CHARGE(I) = ICG1(I)
         do k = 1, NB_PRIME_ELEMENTS
            species_composition(K, I) = gas_species_composition(K, I)
         end do
      end do
      do I = 1, nb_species_for_grain
         species_name(nb_species_for_gas + I) = surface_species_label(I)
         SPECIES_CHARGE(nb_species_for_gas + I) = ICG2(I)
         do k = 1, NB_PRIME_ELEMENTS
            species_composition(K, nb_species_for_gas + I) = grain_species_composition(K, I)
         end do
      end do

      return
   end subroutine read_species

!%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
!> @author
!> Christophe Cossou
!
!> @date 2014
!
! DESCRIPTION:
!> @brief Read simulation parameters from the file parameters.in
!
!%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   subroutine read_parameters_in()
      use, intrinsic :: iso_fortran_env
      use global_variables

      character(len=80) :: line
      character(len=1), parameter :: comment_character = '!' !< character that will indicate that the rest of the line is a comment
      integer :: comment_position !< the index of the comment character on the line. if zero, there is none on the current string
      integer :: err !< to store the state of a read instruction

      logical :: isParameter, isDefined
      character(len=80) :: identificator, val
!------------------------------------------------------------------------------

      inquire (file=input_filenames%parameters, exist=isDefined)
      if (isDefined) then

         open (10, file=input_filenames%parameters, status='old')

         do
            read (10, '(a)', iostat=err) line
            if (err /= 0) exit

            ! We get only what is on the left of an eventual comment parameter
            comment_position = index(line, comment_character)

            ! if there are comments on the current line, we get rid of them
            if (comment_position /= 0) then
               line = line(1:comment_position - 1)
            end if

            call get_parameter_value(line, isParameter, identificator, val)

            if (isParameter) then
               select case (identificator)
                  ! Solver
               case ('relative_tolerance')
                  read (val, '(e12.6)') RELATIVE_TOLERANCE
               case ('absolute_tolerance')
                  read (val, '(e12.6)') ABSOLUTE_TOLERANCE

                  !Switches
               case ('is_3_phase')
                  read (val, '(i2)') is_3_phase

               case ('is_compute_zeta')
                  read (val, '(i2)') is_compute_zeta

               case ('is_dust_1D')
                  read (val, '(i2)') is_dust_1D

               case ('is_grain_reactions')
                  read (val, '(i2)') IS_GRAIN_REACTIONS

               case ('is_h2_adhoc_form')
                  read (val, '(i2)') IS_H2_ADHOC_FORM

               case ('preliminary_test')
                  read (val, '(i2)') IS_TEST

               case ('is_absorption_h2')
                  read (val, '(i2)') is_absorption_h2

               case ('is_absorption_co')
                  read (val, '(i2)') is_absorption_co

               case ('is_absorption_n2')
                  read (val, '(i2)') is_absorption_n2

               case ('is_photodesorb')
                  read (val, '(i2)') is_photodesorb

               case ('is_radiolysis')
                  read (val, '(i2)') is_radiolysis

               case ('is_chem_des')
                  read (val, '(i2)') is_chem_des

               case ('is_nondiffusive_chem')
                  read (val, '(i2)') is_nondiffusive_chem

               case ('is_er_cir')
                  read (val, '(i2)') is_er_cir

               case ('grain_tunneling_diffusion')
                  read (val, '(i2)') GRAIN_TUNNELING_DIFFUSION

               case ('conservation_type')
                  read (val, '(i2)') CONSERVATION_TYPE

               case ('structure_type')
                  read (val, *) STRUCTURE_TYPE

                  ! 1D definitions
               case ('spatial_resolution')
                  read (val, '(i4)') spatial_resolution

                  ! Gas phase
               case ('initial_gas_density')
                  read (val, '(e12.6)') initial_gas_density

               case ('initial_gas_temperature')
                  read (val, '(e12.6)') initial_gas_temperature

               case ('initial_visual_extinction')
                  read (val, '(e12.6)') INITIAL_VISUAL_EXTINCTION

               case ('initial_cr_ionisation_rate')
                  read (val, '(e12.6)') INITIAL_CR_IONISATION_RATE

               case ('uv_flux')
                  read (val, '(e12.6)') UV_FLUX

                  ! Grain
               case ('initial_dust_temperature')
                  read (val, '(e12.6)') initial_dust_temperature

               case ('initial_dtg_mass_ratio')
                  read (val, '(e12.6)') initial_dtg_mass_ratio

               case ('sticking_coeff_neutral')
                  read (val, '(e12.6)') sticking_coeff_neutral

               case ('sticking_coeff_positive')
                  read (val, '(e12.6)') sticking_coeff_positive

               case ('sticking_coeff_negative')
                  read (val, '(e12.6)') sticking_coeff_negative

               case ('grain_density')
                  read (val, '(e12.6)') GRAIN_DENSITY

               case ('grain_radius')
                  read (val, '(e12.6)') GRAIN_RADIUS

               case ('diffusion_barrier_thickness')
                  read (val, '(e12.6)') DIFFUSION_BARRIER_THICKNESS

               case ('surface_site_density')
                  read (val, '(e12.6)') SURFACE_SITE_DENSITY

               case ('diff_binding_ratio_surf')
                  read (val, '(e12.6)') DIFF_BINDING_RATIO_SURF

               case ('diff_binding_ratio_mant')
                  read (val, '(e12.6)') DIFF_BINDING_RATIO_MANT

               case ('chemical_barrier_thickness')
                  read (val, '(e12.6)') CHEMICAL_BARRIER_THICKNESS

               case ('cr_peak_grain_temp')
                  read (val, '(e12.6)') CR_PEAK_GRAIN_TEMP

               case ('cr_peak_duration')
                  read (val, '(e12.6)') CR_PEAK_DURATION

               case ('Fe_ionisation_rate')
                  read (val, '(e12.6)') FE_IONISATION_RATE

               case ('vib_to_dissip_freq_ratio')
                  read (val, '(e12.6)') VIB_TO_DISSIP_FREQ_RATIO

               case ('fraction_enthalpy1')
                  read (val, '(e12.6)') fraction_enthalpy1

               case ('fraction_enthalpy2')
                  read (val, '(e12.6)') fraction_enthalpy2

               case ('ED_H2')
                  read (val, '(e12.6)') ED_H2

                  ! Outputs
               case ('nb_outputs')
                  read (val, '(i4)') NB_OUTPUTS

               case ('start_time')
                  read (val, '(e12.6)') START_TIME

               case ('stop_time')
                  read (val, '(e12.6)') STOP_TIME

               case ('output_type')
                  read (val, *) OUTPUT_TYPE

                  ! Initial abundances
               case ('minimum_initial_abundance')
                  read (val, '(e12.6)') MINIMUM_INITIAL_ABUNDANCE

               case ('is_structure_evolution')
                  read (val, '(i2)') IS_STRUCTURE_EVOLUTION

               case ('grain_temperature_type')
                  read (val, *) GRAIN_TEMPERATURE_TYPE

               case default
                  write (*, *) 'Warning: An unknown parameter has been found'
                  write (*, *) "identificator='", trim(identificator), "' ; value(s)='", trim(val), "'"
               end select
            end if
         end do
         close (10)

      else
         write (*, *) 'Warning: The file "parameters.in" does not exist. Default values have been used'
      end if

      START_TIME = START_TIME*YEAR
      STOP_TIME = STOP_TIME*YEAR

      if ((STRUCTURE_TYPE == '0D') .and. (spatial_resolution /= 1)) then
         write (Error_unit, '(a,i0,a)') 'Error: In 0D, we must have one point (spatial_resolution=', spatial_resolution, ')'
         call exit(22)
      end if

      if ((STRUCTURE_TYPE /= '0D') .and. (spatial_resolution == 1)) then
         write (Error_unit, '(a,i0,a)') &
            'Error: In 1D, we must have more than one point (spatial_resolution=', spatial_resolution, ')'
         call exit(22)
      end if

      if ((STRUCTURE_TYPE /= '0D') .and. (IS_STRUCTURE_EVOLUTION /= 0)) then
         write (Error_unit, *) &
            'Error: In 1D, structure evolution is currently not supported. If is_structure_evolution=1, you must have'
         write (Error_unit, *) '       structure_type="0D"'

         call exit(23)
      end if

      return
   end subroutine read_parameters_in

!%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
!> @author
!> Christophe Cossou
!
!> @date 2014
!
! DESCRIPTION:
!> @brief subroutine that write the simulation parameters into the file 'parameters.out'
!
!%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   subroutine write_parameters()
      use, intrinsic :: iso_fortran_env
      use global_variables

      character(len=:), allocatable :: filename
      character(len=:), allocatable :: cp_command

      filename = input_filenames%parameters

      ! Copy the old file into a *.bak version just in case
      cp_command = 'cp '//trim(filename)//' '//trim(filename)//'.bak'
      call system(cp_command)

      open (10, file=filename)
      write (10, '(a)') "!# ------------------------------------------------"
      write (10, '(a)') "!# Parameter file for various properties of the disk."
      write (10, '(a)') "!# ------------------------------------------------"
      write (10, '(a)') "!# blanck line or with spaces will be skipped."
      write (10, '(a)') "!# In fact, the only lines that matter are non commented lines with a"
      write (10, '(a)') "!# '=' character to distinguish the identificator and the value(s)"
      write (10, '(a)') "!# (each value must be separated with at least one space."
      write (10, '(a)') "!# Line must not be longer than 80 character, but comments can be far"
      write (10, '(a)') "!# bigger than that, even on line with a parameter to read."

      write (10, '(a)') ""
      write (10, '(a)') "!*****************************"
      write (10, '(a)') "!*   Switch 2/3 phase model  *"
      write (10, '(a)') "!*****************************"
      write (10, '(a)') ""
      write (10, '(a,i0,a)') 'is_3_phase = ', is_3_phase, ' ! 0: 2 phase, 1: 3 phase'
      write (10, '(a)') ""
      write (10, '(a)') "!*****************************"
      write (10, '(a)') "!*          Switches         *"
      write (10, '(a)') "!*****************************"
      write (10, '(a)') ""
      write (10, '(a,i0,a)') 'preliminary_test = ', IS_TEST, ' ! Will or will not do comprehensive tests &
      &before the simulation. Switch it off when launching thousands or simulations'
      write (10, '(a,i0,a)') 'is_structure_evolution = ', IS_STRUCTURE_EVOLUTION, &
      ' ! If 1, physical structure properties evolve with &
                            &time, values come from structure_evolution.dat file that must exists'
      write (10, '(a,a,a)') 'grain_temperature_type = ', trim(GRAIN_TEMPERATURE_TYPE), &
      ' ! fixed, gas, table_evolv, table_1D, computed &
                                                      &or computed_hocuk'
      write (10, '(a)') '! fixed: Tgrain = initial_dust_temperature. ;'
      write (10, '(a)') '! gas: Tgrain = Tgas ; '
      write (10, '(a)') '! table_evolv: Tgrain is interpolated from structure_evolution.dat data file (5th optional column) ; '
      write (10, '(a)') '! table_1D: Tgrain is read in the 1D_static. dat file (5th column) ; '
      write (10, '(a)') '! computed: calculated from uv_flux and visual extinction by radiative equilibrium'
      write (10, '(a)') '! computed_hocuk: computes the dust temperature using the approximation from Hocuk et al. (2017) &
                        &(as a function of Av and UV_FLUX).'
      write (10, '(a,i0,a)') 'is_compute_zeta = ', is_compute_zeta, ' ! Computation of zeta using equations 6 and 7 of &
                        & Clement et al. (2023) (1=activated)'
      write (10, '(a,i0,a)') 'is_dust_1D = ', is_dust_1D, &
         ' ! Reading the grain abundance and the NH/AV factor in the 1D_static.dat file (mostly for disks)'
      write (10, '(a,i0,a)') 'is_grain_reactions = ', IS_GRAIN_REACTIONS, ' ! Accretion, grain surface reactions'
      write (10, '(a,i0,a)') 'is_h2_adhoc_form = ', IS_H2_ADHOC_FORM, ' ! Ad hoc formation of H2 on grain surfaces (1=activated)'
      write (10, '(a,i0,a)') 'is_absorption_h2 = ', is_absorption_h2, ' ! H2 self-shielding from Lee & Herbst (1996) (1=activated)'
      write (10, '(a,i0,a)') 'is_absorption_co = ', is_absorption_co, ' ! CO self-shielding. (1: Lee & Herbst (1996), &
                                                                   &   2: Visser et al. (2009)'
      write (10, '(a,i0,a)') 'is_absorption_n2 = ', is_absorption_n2, ' ! N2 self-shielding from Li et al. (2013) (1=activated)'
      write (10, '(a,i0,a)') 'is_photodesorb = ', is_photodesorb, &
         ' ! Switch to turn on the photodesorption of ices '
      write (10, '(a,i0,a)') 'is_radiolysis = ', is_radiolysis, &
         ' ! Switch to turn on the radiolysis of ices '

      write (10, '(a,i0,a)') 'is_chem_des = ', is_chem_des, &
         ' ! Flag for chemical desorption (0: no desorption,  1: Garrod 2007, 2: Minissale et al. 2016, 3: Fredon et al. 2018)'
      write (10, '(a,i0,a)') 'is_nondiffusive_chem = ', is_nondiffusive_chem, &
         ' ! Flag for non-diffusive chemistry (0: none, 1: Jin & Garrod 2020, 2: Shingledecker et al. 2019)'
      write (10, '(a,i0,a)') 'is_er_cir = ', is_er_cir, &
         ' ! Switch to turn on Eley-Rideal and Complex Induced Reaction mechanisms (default=0: deactivated)'
      write (10, '(a,i0,a)') 'grain_tunneling_diffusion = ', GRAIN_TUNNELING_DIFFUSION, &
         ' ! 0=thermal; 1= QM for H and H2 only; 2=QM for all species depending on mass'
      write (10, '(a,i0,a)') 'conservation_type = ', CONSERVATION_TYPE, &
         ' ! 0=only e- conserved; 1=elem #1 conserved, 2=elem #1 & #2, etc'
      write (10, '(a)') ""
      write (10, '(a)') "!*****************************"
      write (10, '(a)') "!*      1D and diffusion     *"
      write (10, '(a)') "!*****************************"
      write (10, '(a)') "!(diffusion is for species, not the structure)"
      write (10, '(a)') ""
      write (10, '(a,a,a)') 'structure_type = ', trim(STRUCTURE_TYPE), ' ! 0D, 1D_no_diff'
      write (10, '(a,i0,a)') 'spatial_resolution = ', spatial_resolution, &
         ' ! If 1, we are in 0D, else, we are in 1D, with diffusion between gas boxes. Number of lines in 1D.'
      write (10, '(a)') ""
      write (10, '(a)') "!*****************************"
      write (10, '(a)') "!*    Gas phase parameters   *"
      write (10, '(a)') "!*****************************"
      write (10, '(a)') ""
      write (10, '(a,es10.3e2,a)') 'initial_gas_density = ', initial_gas_density, ' ! initial gas density [part/cm-3]'
      write (10, '(a,es10.3e2,a)') 'initial_gas_temperature = ', initial_gas_temperature, ' ! initial gas temperature [K]'
      write (10, '(a,es10.3e2,a)') 'initial_visual_extinction = ', INITIAL_VISUAL_EXTINCTION, ' ! initial visual extinction'
      write (10, '(a,es10.3e2,a)') 'initial_cr_ionisation_rate = ', INITIAL_CR_IONISATION_RATE, &
         ' ! cosmic ray ionisation rate [s-1] (standard=1.3e-17)'
      write (10, '(a,es10.3e2,a)') 'uv_flux = ', UV_FLUX, &
         ' ! Scale factor for the UV flux, in unit of the reference flux (1.=nominal)'
      write (10, '(a)') ""
      write (10, '(a)') "!*****************************"
      write (10, '(a)') "!*      Grain parameters     *"
      write (10, '(a)') "!*****************************"
      write (10, '(a)') ""
      write (10, '(a,es10.3e2,a)') 'initial_dust_temperature = ', initial_dust_temperature, ' ! initial dust temperature [K]&
                                  & when grain_temperature_type=fixed'
      write (10, '(a,es10.3e2,a)') 'initial_dtg_mass_ratio = ', initial_dtg_mass_ratio, ' ! dust-to-gas ratio by mass'
      write (10, '(a,es10.3e2,a)') 'sticking_coeff_neutral = ', sticking_coeff_neutral, ' ! sticking coeff for neutral species'
      write (10, '(a,es10.3e2,a)') 'sticking_coeff_positive = ', sticking_coeff_positive, ' ! sticking coeff for positive species'
      write (10, '(a,es10.3e2,a)') 'sticking_coeff_negative = ', sticking_coeff_negative, ' ! sticking coeff for negative species'
      write (10, '(a,es10.3e2,a)') 'grain_density = ', GRAIN_DENSITY, ' ! mass density of grain material'
      write (10, '(a,es10.3e2,a)') 'grain_radius = ', grain_radius, ' ! grain radius [cm]'
      write (10, '(a,es10.3e2,a)') 'diffusion_barrier_thickness = ', DIFFUSION_BARRIER_THICKNESS, ' ! Barrier thickness [cm]'
      write (10, '(a,es10.3e2,a)') 'surface_site_density = ', SURFACE_SITE_DENSITY, ' ! site density on one grain [cm-2]'
      write (10, '(a,es10.3e2,a)') 'diff_binding_ratio_surf = ', DIFF_BINDING_RATIO_SURF, &
         ' ! Ratio used to compute the DIFFUSION_BARRIER from the BINDING_ENERGY if not known (surface species)'
      write (10, '(a,es10.3e2,a)') 'diff_binding_ratio_mant = ', DIFF_BINDING_RATIO_MANT, &
         ' ! Ratio used to compute the DIFFUSION_BARRIER from the BINDING_ENERGY if not known  (mantle species)'
      write (10, '(a,es10.3e2,a)') 'chemical_barrier_thickness = ', CHEMICAL_BARRIER_THICKNESS, &
         ' ! grain reaction activation energy barrier width. [cm]'
      write (10, '(a,es10.3e2,a)') 'cr_peak_grain_temp = ', CR_PEAK_GRAIN_TEMP, ' ! peak grain temperature [K] (CR heating)'
      write (10, '(a,es10.3e2,a)') 'cr_peak_duration = ', CR_PEAK_DURATION, ' ! duration [s] of peak grain temperature'
      write (10, '(a,es10.3e2,a)') 'Fe_ionisation_rate = ', FE_IONISATION_RATE, ' ! (cosmic) Fe-ion--grain encounter [s-1 grain-1] '
      write (10, '(a,es10.3e2,a)') &
         '!! (for 0.1 micron grain) For cosmic photo desorptions, only Fe-ions are efficient to heat grains. '
      write (10, '(a,es10.3e2,a)') 'vib_to_dissip_freq_ratio = ', VIB_TO_DISSIP_FREQ_RATIO, &
         ' ! [no unit] The ratio of the surface-molecule bond frequency to the frequency at'
      write (10, '(a)') &
         '!! which energy is lost to the grain surface. Used for the RRK (Rice Ramsperger-Kessel) desorption mechanism'
      write (10, '(a)') '!! (see Garrod el al. 2007 for more). Assumed to be 1% by default.'
      write (10, '(a,es10.3e2,a)') 'fraction_enthalpy1 = ', fraction_enthalpy1, &
         ' ! Fraction of the enthalpy of reaction transferred to the product in case of 1 product for the chemical '
      write (10, '(a)') &
         '!! evaporation of Fredon et al. '
      write (10, '(a,es10.3e2,a)') 'fraction_enthalpy2 = ', fraction_enthalpy2, &
         ' ! Fraction of the enthalpy of reaction transferred to the products in case of 2 products for the chemical '
      write (10, '(a)') &
         '!! evaporation of Fredon et al. '

      write (10, '(a,es10.3e2,a)') 'ED_H2 = ', ED_H2, &
         ' ! H2 binding energy over itself. Used for the desorption encounter mechanism. in K. '
      write (10, '(a)') ""
      write (10, '(a)') "!*****************************"
      write (10, '(a)') "!*  Integration and Outputs  *"
      write (10, '(a)') "!*****************************"
      write (10, '(a)') ""
      write (10, '(a,es10.3e2,a)') 'start_time = ', START_TIME/YEAR, ' ! [yrs] first output time'
      write (10, '(a,es10.3e2,a)') 'stop_time = ', STOP_TIME/YEAR, ' ! [yrs] last output time'
      write (10, '(a,i0,a)') 'nb_outputs = ', NB_OUTPUTS, ' ! Total number of outputs (used for linear or log spaced outputs)'
      write (10, '(a,a,a)') 'output_type = ', trim(OUTPUT_TYPE), ' ! linear, log'
      write (10, '(a)') '! linear: Output times are linearly spaced'
      write (10, '(a)') '! log   : Outputs times are log-spaced'
      write (10, '(a,es10.3e2, a)') 'relative_tolerance = ', RELATIVE_TOLERANCE, ' ! Relative tolerance of the solver'
      write (10, '(a,es10.3e2, a)') 'absolute_tolerance = ', ABSOLUTE_TOLERANCE, ' ! Relative tolerance of the solver'
      write (10, '(a,es10.4e2,a)') 'minimum_initial_abundance = ', MINIMUM_INITIAL_ABUNDANCE, ' ! default minimum initial &
                                 &fraction abundance'
      close (10)

   end subroutine write_parameters

!%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
!> @author
!> Christophe Cossou
!
!> @date 2014
!
! DESCRIPTION:
!> @brief Write information in an output file, notably the commit and branch of the compiled binary
!! Also show if the current version had uncommitted modification that can't
!! be traced.
!
!%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   subroutine write_general_infos()
      use, intrinsic :: iso_fortran_env
      use git_infos
      use global_variables

      character(len=80), parameter :: filename = 'info.out'

      open (10, file=filename)
      write (10, '(a)') '!----------------------------'
      write (10, '(a)') '!     Nautilus Version      |'
      write (10, '(a)') '!----------------------------'
      write (10, '(a,a)') 'branch = ', trim(branch)
      write (10, '(a,a)') 'commit = ', trim(commit)
      write (10, '(a,a)') '!', trim(modifs)
      write (10, '(a)') ""
      write (10, '(a)') '!----------------------------'
      write (10, '(a)') '!      General infos        |'
      write (10, '(a)') '!----------------------------'
      write (10, '(a,i0)') 'Maximum number of non-zeros values in jacobian = ', nb_nonzeros_values
      close (10)

   end subroutine write_general_infos

!%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
!> @author
!> Christophe Cossou
!
!> @date 2014
!
! DESCRIPTION:
!> @brief subroutine that try to split the line in two part, given a
!! separator value (set in parameter of the subroutine)
!
!> @warning The first character of the parameter value MUST NOT be a string. All spaces will be truncated
!
!%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   subroutine get_parameter_value(line, isParameter, id, val)
      use, intrinsic :: iso_fortran_env

      ! Input
      character(len=80), intent(in) :: line !< [in] Input line in which we want to retrieve a parameter and its value

      ! Output
      logical, intent(out) :: isParameter !< [out] a boolean to say whether or not there is a parameter on this line.
!! i.e if there is an occurrence of the separator in the input line
      character(len=80), intent(out) :: id !< [out] the name of the parameter
      character(len=80), intent(out) :: val !< [out] a string that contains the value(s) associated with the parameter name.
!!         Note that a special attention is given to the fact that the first character of 'val' must NOT be a 'space'

      ! Local
      character(len=1), parameter :: SEP = '=' ! the separator of a parameter line
      character(len=1) :: first_character
      integer :: id_first_char
      integer :: sep_position ! an integer to get the position of the separator

      !------------------------------------------------------------------------------

      sep_position = index(line, SEP)

      if (sep_position /= 0) then
         isParameter = .true.
         id = line(1:sep_position - 1)

         id_first_char = sep_position + 1
         first_character = line(id_first_char:id_first_char)
         do while (first_character == ' ')
            id_first_char = id_first_char + 1
            first_character = line(id_first_char:id_first_char)
         end do
         val = line(id_first_char:)
      else
         isParameter = .false.
      end if

   end subroutine get_parameter_value

!%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
!> @author
!> Christophe Cossou
!
!> @date 2014
!
! DESCRIPTION:
!> @brief Read abundances from abundances.in file. All abundances not defined
!! here will have the default value MINIMUM_INITIAL_ABUNDANCE
!
!%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   subroutine read_abundances()
! Writes 1D outputs
      use, intrinsic :: iso_fortran_env
      use global_variables
      use utilities, only: get_linenumber

! Locals
      character(len=:), allocatable :: filename
      integer :: i, j

      real(double_precision), allocatable, dimension(:) :: temp_abundances
      character(len=11), allocatable, dimension(:) :: temp_names
      integer :: nb_lines

      character(len=80) :: line
      character(len=1), parameter :: comment_character = '!' ! character that will indicate that the rest of the line is a comment
      integer :: comment_position ! the index of the comment character on the line. if zero, there is none on the current string
      integer :: err ! to store the state of a read instruction

      logical :: isParameter, isDefined
      character(len=80) :: identificator, val

      filename = input_filenames%abundances

      call get_linenumber(filename, nb_lines)

      allocate (temp_abundances(nb_lines))
      allocate (temp_names(nb_lines))

      temp_abundances(1:nb_lines) = 0.0d0
      temp_names(1:nb_lines) = ''

      !------------------------------------------------------------------------------

      inquire (file=filename, exist=isDefined)
      if (isDefined) then

         open (10, file=filename, status='old')
         i = 1
         do
            read (10, '(a)', iostat=err) line
            if (err /= 0) exit

            ! We get only what is on the left of an eventual comment parameter
            comment_position = index(line, comment_character)

            ! if there are comments on the current line, we get rid of them
            if (comment_position /= 0) then
               line = line(1:comment_position - 1)
            end if

            call get_parameter_value(line, isParameter, identificator, val)

            if (isParameter) then
               read (val, '(e12.6)') temp_abundances(I)
               read (identificator, *) temp_names(I)
               i = i + 1
            end if
         end do
         close (10)
      end if

! We check if all species in abundances.in exists in the simulation
      do j = 1, nb_lines
         err = 1
         do i = 1, nb_species
            if (temp_names(j) == species_name(i)) then
               err = 0 ! The species exist
            end if
         end do

         if (err == 1) then
            write (*, *) j
            write (*, *) temp_names
            write (Error_Unit, *) 'Input species "', trim(temp_names(j)), '" in "', trim(filename), &
               '" do not match those in reaction file'
            call exit(2)
         end if
      end do

! Set initial abundances================================================
      abundances(1:nb_species, 1:spatial_resolution) = MINIMUM_INITIAL_ABUNDANCE

! Initial abundance for one species is assumed to be the same throughout the 1D structure initially
      do i = 1, nb_species
         do j = 1, nb_lines
            if ((species_name(i) == temp_names(j)) .and. (temp_abundances(j) /= 0.0D0)) then
               abundances(i, 1:spatial_resolution) = temp_abundances(j)
            end if
         end do
      end do

      deallocate (temp_abundances)
      deallocate (temp_names)

      return
   end subroutine read_abundances

!%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
!> @author
!> Christophe Cossou
!
!> @date 2014
!
! DESCRIPTION:
!> @brief Read name and mass of all 'basic' elements (basic brick for molecules
!! such as H, He and so on).
!
!%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   subroutine read_element_in()
! Writes 1D outputs
      use, intrinsic :: iso_fortran_env
      use global_variables
      use utilities

! Locals
      character(len=:), allocatable :: filename
      character(len=:), allocatable :: filename_gas
      character(len=:), allocatable :: filename_grain

      character(len=80) :: line
      character(len=1), parameter :: comment_character = '!' ! character that will indicate that the rest of the line is a comment
      integer :: comment_position ! the index of the comment character on the line. if zero, there is none on the current string
      integer :: err ! to store the state of a read instruction

      logical :: isDefined

      integer :: i
      integer :: nb_columns_gas
      integer :: nb_columns_grain

      ! Fetch filenames from global variables
      filename = network_filenames%element
      filename_gas = network_filenames%gas_species
      filename_grain = network_filenames%grain_species

      inquire (file=filename, exist=isDefined)
      call get_linenumber(filename, NB_PRIME_ELEMENTS)

! We get the number of prime elements
      nb_columns_gas = get_nb_columns(filename_gas)

      if ((nb_columns_gas - 2) /= NB_PRIME_ELEMENTS) then
         write (Error_unit, '(a,i0,a,a,a,i0,a)') 'The number of prime elements is different in "element.in" (', NB_PRIME_ELEMENTS, &
            ') and "', trim(filename_gas), '" (', nb_columns_gas - 2, ') .'
         call exit(6)
      end if

      nb_columns_grain = get_nb_columns(filename_grain)

      if ((nb_columns_grain - 2) /= NB_PRIME_ELEMENTS) then
         write (Error_unit, '(a,i0,a,a,a,i0,a)') 'The number of prime elements is different in "element.in" (', NB_PRIME_ELEMENTS, &
            ') and "', trim(filename_grain), '" (', nb_columns_grain - 2, ') .'
         call exit(6)
      end if

! We allocate global variables
      allocate (element_name(NB_PRIME_ELEMENTS))
      allocate (elemental_mass(NB_PRIME_ELEMENTS))

      element_name(1:NB_PRIME_ELEMENTS) = ''
      elemental_mass(1:NB_PRIME_ELEMENTS) = 0.0d0

      if (isDefined) then

         open (10, file=filename, status='old')
         i = 1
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
               read (line, '(a, f8.3)') element_name(i), elemental_mass(i)
               i = i + 1
            end if
         end do
         close (10)
      end if

! Other operations are done once species from gas and grain are read, because we need the indexes of all prime element in those arrays

      return
   end subroutine read_element_in
end module input_output
