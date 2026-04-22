module configuration
   use numerical_types
   implicit none(type, external)

   public

   type filenames_t
      !< This structure represents the filenames of the nautilus inputs
      character(len=:), allocatable :: parameters
      character(len=:), allocatable :: abundances

      character(len=:), allocatable :: structure_evolution !< providing the structure of the source evolving with time
      character(len=:), allocatable :: oneD_static !< providing the 1D static physical structure of a source

      character(len=:), allocatable :: netcdf_output
   end type filenames_t

   type network_filenames_t
      ! < This structure represents the filenames of the chemistry network
      character(len=:), allocatable :: element

      character(len=:), allocatable :: gas_species
      character(len=:), allocatable :: grain_species

      character(len=:), allocatable :: gas_reactions
      character(len=:), allocatable :: grain_reactions

      character(len=:), allocatable :: surface_parameters
   end type network_filenames_t

   type behavior_flags_t
      logical :: silence_log_write = .false. !< (Flag: --silence)
      logical :: no_solver_for_test = .false. !< (Flag) Allows disabling the call to the solver,
      !< to quickly validate the IO of the code

      logical :: enable_rate_d = .false. !< Enable support for 4 column rates
   end type behavior_flags_t

contains
   pure function get_default_filenames() result(filenames)
      type(filenames_t) :: filenames

      filenames = filenames_t( &
                  parameters='parameters.in', &
                  abundances='abundances.in', &
                  structure_evolution='structure_evolution.dat', &
                  oneD_static='1D_static.dat' &
                  )
   end function get_default_filenames

   pure function get_default_network_filenames() result(filenames)
      type(network_filenames_t) :: filenames

      filenames = network_filenames_t( &
                  element='element.in', &
                  gas_species='gas_species.in', &
                  grain_species='grain_species.in', &
                  gas_reactions='gas_reactions.in', &
                  grain_reactions='grain_reactions.in', &
                  surface_parameters='surface_parameters.in' &
                  )
   end function get_default_network_filenames

   pure function get_default_behavior_flags() result(behavior_flags)
      type(behavior_flags_t) :: behavior_flags

      behavior_flags = behavior_flags_t(silence_log_write=.false., no_solver_for_test=.false., enable_rate_d=.false.)
   end function get_default_behavior_flags

   pure function network_from_directory(dir, default_network_filenames) result(filenames)
      character(len=*), intent(in) :: dir
      type(network_filenames_t), intent(in), optional :: default_network_filenames
      type(network_filenames_t), allocatable :: filenames

      character(len=:), allocatable :: prefix
      integer :: n

      if (present(default_network_filenames)) then
         filenames = default_network_filenames
      else
         filenames = get_default_network_filenames()
      end if

      n = len_trim(dir)
      if (n == 0) then
         prefix = ''
      else if (dir(n:n) /= '/') then
         prefix = trim(dir)//'/'
      else
         prefix = trim(dir)
      end if

      ! patch the filenames to take into account the directory
      filenames%element = prefix//filenames%element

      filenames%gas_species = prefix//filenames%gas_species
      filenames%grain_species = prefix//filenames%grain_species

      filenames%gas_reactions = prefix//filenames%gas_reactions
      filenames%grain_reactions = prefix//filenames%grain_reactions

      filenames%surface_parameters = prefix//filenames%surface_parameters
   end function network_from_directory

   ! CLI Parsing:
   subroutine parse_command_arguments_files(input_filenames, network_filenames, behavior_flags)
      !< This subroutine allow to override file inputs using command line argument
      !      use global_variables, only: silence_log_write, no_solver_for_test

      type(filenames_t), intent(inout) :: input_filenames
      type(network_filenames_t), intent(inout) :: network_filenames
      type(behavior_flags_t), intent(inout) :: behavior_flags

      integer :: i, argc
      character(len=4096) :: arg, val

      argc = command_argument_count()

      do i = 1, argc
         call get_command_argument(i, arg)

         ! Allow to target a directory for the network files
         if (starts_with(arg, '--network=')) then
            val = arg(len('--network=') + 1:)
            network_filenames = network_from_directory(val, network_filenames)

            ! Allow to override `filenames_t` content.
         else if (starts_with(arg, '--parameters=')) then
            val = arg(len('--parameters=') + 1:)
            input_filenames%parameters = trim(val)
         else if (starts_with(arg, '--abundances=')) then
            val = arg(len('--abundances=') + 1:)
            input_filenames%abundances = trim(val)
         else if (starts_with(arg, '--structure-evolution=')) then
            val = arg(len('--structure-evolution=') + 1:)
            input_filenames%structure_evolution = trim(val)
         else if (starts_with(arg, '--1D-static=')) then
            val = arg(len('--1D-static=') + 1:)
            input_filenames%oneD_static = trim(val)
         else if (starts_with(arg, '--output=')) then
            val = arg(len('--output=') + 1:)
            input_filenames%netcdf_output = trim(val)

         else if (arg == '--silent') then
            behavior_flags%silence_log_write = .true.
         else if (arg == '--enable-rate-d') then
            behavior_flags%enable_rate_d = .true.
         else if (arg == '--no-solver-for-test') then
            ! Custom flag for test
            behavior_flags%no_solver_for_test = .true.

         else
            print *, 'Warning: unknown argument: ', trim(arg)
         end if
      end do

   end subroutine parse_command_arguments_files

   pure logical function starts_with(str, prefix)
      character(len=*), intent(in) :: str, prefix
      starts_with = str(1:min(len(str), len(prefix))) == prefix
   end function starts_with
end module configuration
