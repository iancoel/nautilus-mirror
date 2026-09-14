!******************************************************************************
! MODULE: nautilus_netcdf_io
!******************************************************************************
!
! DESCRIPTION:
!> @brief Implement write calls a single netcdf file.
!
!******************************************************************************

module nautilus_netcdf_io
   use, intrinsic :: iso_fortran_env, only: fp => real64
   use netcdf, only: NF90_FP => NF90_DOUBLE
   implicit none(type, external)
   private

   type nautilus_output_shape
      ! This struct store the shape of the outputs.
      integer :: nb_outputs ! Number of timesteps.
      integer :: nb_spatial ! Number of spatial point.
      integer :: nb_species ! Number of species.
      integer :: nb_reactions ! Number of reactions.
      integer :: nb_elemental_species ! Number of elemental species.
      integer :: nb_mol_column_density = 4
   end type nautilus_output_shape

   type nautilus_netcdf_coordinate_ids
      ! `id` for the dimensions/variables of coordinated.
      integer :: str_11 ! root
      integer :: str_20 ! root
      integer :: str_40 ! root
      integer :: str_reaction ! root

      integer :: time ! root
      integer :: spatial ! root

      integer :: elemental_species ! root
      integer :: reactants ! network
      integer :: products ! network

      integer :: species ! root
      integer :: reactions ! root
!      integer :: commit_sha ! root

      integer :: mol_column_density ! physical_parameters
   end type nautilus_netcdf_coordinate_ids

   type nautilus_netcdf_var_ids
      ! `id` for the variables.
      integer :: elemental_abundances
      integer :: abundances
      integer :: rates_coeff
   end type nautilus_netcdf_var_ids

   type nautilus_netcdf_network_ids
      ! `id` for the variables stored in the `network` group.
      integer :: ncid

      integer :: elemental_mass

      integer :: reaction_reactants
      integer :: reaction_products

      integer :: reaction_type
      integer :: reaction_formula
      integer :: reaction_id
   end type nautilus_netcdf_network_ids

   type nautilus_netcdf_physical_parameters_ids
      ! `id` for the variables stored in the `physical-parameters` group.
      integer :: ncid

      integer :: gas_temperature
      integer :: dust_temperature

      integer :: H_number_density
      integer :: visual_extinction

      integer :: CR_IONISATION_RATE_1D

      integer :: col_dens
   end type nautilus_netcdf_physical_parameters_ids

   type nautilus_netcdf_ids
      integer :: ncid ! ncid of the netcdf file.

      ! Coordinates dims/vars
      type(nautilus_netcdf_coordinate_ids) :: cdims
      type(nautilus_netcdf_coordinate_ids) :: cvars

      type(nautilus_netcdf_var_ids) :: vars ! Variables for the `root` group
      ! Variables of the other groups
      type(nautilus_netcdf_network_ids) :: network
      type(nautilus_netcdf_physical_parameters_ids) :: physical_parameters
   end type nautilus_netcdf_ids

   type(nautilus_netcdf_ids) :: ncids ! Internal state for the netcdf dimensions and variables, grouped by coordinates and data variables.

   public nautilus_output_shape, init_netcdf, close_netcdf, write_current_rates, write_current_output, write_H2_CO_col_dens, check, define_real_var
contains
   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   !> @author
   !> Alexandre Mechineau
   !
   !> @date 2025
   !
   ! DESCRIPTION:
   !> @brief Init netcdf file. Create dimensions and variables.
   !
   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   subroutine init_netcdf(filename, shapes)
      use netcdf, only: nf90_netcdf4, nf90_create, nf90_enddef, nf90_put_var

      use git_infos, only: git_commit => commit
      use global_variables, only: grid_sample, species_name, element_name

      ! Arguments
      character(len=*), intent(in) :: filename
      type(nautilus_output_shape), intent(in) :: shapes

      character(LEN=20), dimension(4) :: mol_column_density_default

      ! Values for coordinates
      mol_column_density_default(1) = "H"
      mol_column_density_default(2) = "H2"
      mol_column_density_default(3) = "CO"
      mol_column_density_default(4) = "N2"

      ! Open the file setting `ncid`.
      call check(nf90_create(filename, nf90_netcdf4, ncids%ncid))
      ! Define mode by default:

      ! Define each group: create it, then define its coordinates and variables.
      ! The main group comes first: it holds the dimensions the subgroups reuse.
      call define_main_group(shapes)

      call define_network_group(shapes)
      call define_physical_parameters_group(shapes)

      call define_variables()

      ! End definition
      call check(nf90_enddef(ncids%ncid))

      ! Fill coordinates
      call check(nf90_put_var(ncids%ncid, ncids%cvars%spatial, grid_sample))
      call fill_dataset_strings(ncids%ncid, ncids%cvars%species, species_name)
      call fill_dataset_reactions_str(ncids%ncid, ncids%cvars%reactions)
      call fill_dataset_strings(ncids%physical_parameters%ncid, ncids%cvars%mol_column_density, mol_column_density_default)
      call fill_dataset_strings(ncids%ncid, ncids%cvars%elemental_species, element_name)
!      call check(nf90_put_var(ncids%ncid, ncids%cvars%commit_sha, fstring_to_carray(git_commit), start=[1, 1], count=[40, 1]))

      ! Fill network group coordinates and data
      call fill_network_group()
   end subroutine init_netcdf

   subroutine define_main_group(shapes)
      use global_variables, only: REACTION_STR_LEN
      ! Define the root group: its dimensions, coordinates and variables.
      ! The root group itself is created by `nf90_create` in `init_netcdf`.
      use netcdf, only: nf90_def_dim, nf90_def_var, nf90_put_att, nf90_def_var_deflate
      use netcdf, only: NF90_CHAR, NF90_FP => NF90_DOUBLE

      type(nautilus_output_shape), intent(in) :: shapes

      ! Create the dimensions
      call check(nf90_def_dim(ncid=ncids%ncid, name='time', len=shapes%nb_outputs, dimid=ncids%cdims%time))
      call check(nf90_def_dim(ncids%ncid, 'spatial', shapes%nb_spatial, ncids%cdims%spatial))
      call check(nf90_def_dim(ncids%ncid, 'species', shapes%nb_species, ncids%cdims%species))
      call check(nf90_def_dim(ncids%ncid, 'reactions', shapes%nb_reactions, ncids%cdims%reactions))
!      call check(nf90_def_dim(ncids%ncid, 'commit_sha', 1, ncids%cdims%commit_sha))
      call check(nf90_def_dim(ncids%ncid, 'elemental_species', shapes%nb_elemental_species, ncids%cdims%elemental_species))

      ! Patch for unsupported NF90_STRING.
      call check(nf90_def_dim(ncids%ncid, '__str_11', 11, ncids%cdims%str_11))
      call check(nf90_def_dim(ncids%ncid, '__str_20', 20, ncids%cdims%str_20))
      call check(nf90_def_dim(ncids%ncid, '__str_40', 40, ncids%cdims%str_40))
      call check(nf90_def_dim(ncids%ncid, '__str_reaction', REACTION_STR_LEN, ncids%cdims%str_reaction))

      ! Define the variables to be used as coordinates.
      ! Create the coordinate variables.
      call check(nf90_def_var(ncid=ncids%ncid, name='time', xtype=NF90_FP, dimids=[ncids%cdims%time], varid=ncids%cvars%time))
      call check(nf90_def_var(ncids%ncid, 'spatial', NF90_FP, [ncids%cdims%spatial], ncids%cvars%spatial))

      ! String coordinates
      call check(nf90_def_var(ncids%ncid, 'species', NF90_CHAR, &
                              [ncids%cdims%str_11, ncids%cdims%species], ncids%cvars%species))
      call check(nf90_def_var(ncids%ncid, 'elemental_species', NF90_CHAR, &
                              [ncids%cdims%str_11, ncids%cdims%elemental_species], &
                              ncids%cvars%elemental_species))

      ! This coordinates is an array of strings pretty heavy, use compression on it
      call check(nf90_def_var(ncids%ncid, 'reactions', NF90_CHAR, [ncids%cdims%str_reaction, ncids%cdims%reactions], ncids%cvars%reactions))
      call check(nf90_def_var_deflate(ncids%ncid, ncids%cvars%reactions, shuffle=1, deflate=1, deflate_level=4))

!      call check(nf90_def_var(ncids%ncid, 'commit_sha', NF90_CHAR, [ncids%cdims%str_40, ncids%cdims%commit_sha], ncids%cvars%commit_sha))

      ! Allow xarray to treat the string as utf-8. No more b''-strings.
      call check(nf90_put_att(ncids%ncid, ncids%cvars%species, '_Encoding', 'UTF-8'))
      call check(nf90_put_att(ncids%ncid, ncids%cvars%reactions, '_Encoding', 'UTF-8'))
!      call check(nf90_put_att(ncids%ncid, ncids%cvars%commit_sha, '_Encoding', 'UTF-8'))
      call check(nf90_put_att(ncids%ncid, ncids%cvars%elemental_species, '_Encoding', 'UTF-8'))

      ! Assign units to the coordinate variables.
      ! Setting `''` or `' '` seem to not be supported.
      call check(nf90_put_att(ncid=ncids%ncid, varid=ncids%cvars%time, name='units', values='s'))
      call check(nf90_put_att(ncids%ncid, ncids%cvars%spatial, 'units', 'cm'))
   end subroutine define_main_group

   subroutine define_network_group(shapes)
      use global_variables, only: MAX_REACTANTS, MAX_PRODUCTS
      ! Create the `network` group and define its dimensions, coordinates and variables.
      use netcdf, only: nf90_def_dim, nf90_def_var, nf90_put_att, nf90_def_var_deflate, nf90_def_grp
      use netcdf, only: NF90_INT, NF90_CHAR

      type(nautilus_output_shape), intent(in) :: shapes

      ! Create the group
      call check(nf90_def_grp(ncids%ncid, 'network', ncids%network%ncid))

      ! Dimensions
      call check(nf90_def_dim(ncids%network%ncid, 'reactants', MAX_REACTANTS, ncids%cdims%reactants))
      call check(nf90_def_dim(ncids%network%ncid, 'products', MAX_PRODUCTS, ncids%cdims%products))

      ! Coordinates (the `__str_11` dimension is inherited from the root group)
      call check(nf90_def_var(ncids%network%ncid, 'reactants', NF90_CHAR, &
                              [ncids%cdims%str_11, ncids%cdims%reactants], &
                              ncids%cvars%reactants))
      call check(nf90_def_var(ncids%network%ncid, 'products', NF90_CHAR, &
                              [ncids%cdims%str_11, ncids%cdims%products], &
                              ncids%cvars%products))

      ! Allow xarray to treat the string as utf-8. No more b''-strings.
      call check(nf90_put_att(ncids%network%ncid, ncids%cvars%reactants, '_Encoding', 'UTF-8'))
      call check(nf90_put_att(ncids%network%ncid, ncids%cvars%products, '_Encoding', 'UTF-8'))

      ! Variables (the `reactions` dimension is inherited from the root group)
      call check(nf90_def_var(ncids%network%ncid, 'reaction_reactants', NF90_INT, &
                              [ncids%cdims%reactants, ncids%cdims%reactions], &
                              ncids%network%reaction_reactants))
      call check(nf90_def_var(ncids%network%ncid, 'reaction_products', NF90_INT, &
                              [ncids%cdims%products, ncids%cdims%reactions], &
                              ncids%network%reaction_products))

      call define_real_var(ncids%network%ncid, 'elemental_mass', &
                           [ncids%cdims%elemental_species], &
                           ncids%network%elemental_mass, units='AMU')

      call check(nf90_def_var(ncids%network%ncid, 'reaction_type', NF90_INT, [ncids%cdims%reactions], ncids%network%reaction_type))
      call check(nf90_def_var(ncids%network%ncid, 'reaction_formula', NF90_INT, [ncids%cdims%reactions], ncids%network%reaction_formula))
      call check(nf90_def_var(ncids%network%ncid, 'reaction_id', NF90_INT, [ncids%cdims%reactions], ncids%network%reaction_id))
   end subroutine define_network_group

   subroutine define_physical_parameters_group(shapes)
      ! Create the `physical-parameters` group and define its dimensions, coordinates and variables.
      use netcdf, only: nf90_def_dim, nf90_def_var, nf90_put_att, nf90_def_var_deflate, nf90_def_grp
      use netcdf, only: NF90_CHAR

      type(nautilus_output_shape), intent(in) :: shapes

      integer :: shared_dims(2)

      ! Create the group
      call check(nf90_def_grp(ncids%ncid, 'physical-parameters', ncids%physical_parameters%ncid))

      ! Create the dimensions
      call check(nf90_def_dim(ncids%physical_parameters%ncid, 'mol_column_density', shapes%nb_mol_column_density, ncids%cdims%mol_column_density))

      ! Create the coordinates
      call check(nf90_def_var(ncids%physical_parameters%ncid, 'mol_column_density', NF90_CHAR, &
                              [ncids%cdims%str_20, ncids%cdims%mol_column_density], &
                              ncids%cvars%mol_column_density))

      ! Allow xarray to treat the string as utf-8. No more b''-strings.
      call check(nf90_put_att(ncids%physical_parameters%ncid, ncids%cvars%mol_column_density, '_Encoding', 'UTF-8'))

      shared_dims = [ncids%cdims%spatial, ncids%cdims%time]

      call define_real_var(ncids%physical_parameters%ncid, 'gas_temperature', shared_dims, ncids%physical_parameters%gas_temperature, units='K')
      call define_real_var(ncids%physical_parameters%ncid, 'dust_temperature', shared_dims, ncids%physical_parameters%dust_temperature, units='K')
      call define_real_var(ncids%physical_parameters%ncid, 'H_number_density', shared_dims, ncids%physical_parameters%H_number_density, units='part/cm^3')
      call define_real_var(ncids%physical_parameters%ncid, 'visual_extinction', shared_dims, ncids%physical_parameters%visual_extinction, units='mag')
      call define_real_var(ncids%physical_parameters%ncid, 'CR_IONISATION_RATE_1D', shared_dims, ncids%physical_parameters%CR_IONISATION_RATE_1D, units='s^-1')

      call define_real_var(ncids%physical_parameters%ncid, 'col_dens', &
                           [ncids%cdims%mol_column_density, ncids%cdims%spatial, ncids%cdims%time], &
                           ncids%physical_parameters%col_dens, units='cm^-2')
   end subroutine define_physical_parameters_group

   subroutine define_variables()
      ! Define the variables used to stores values.
      !  Create the netCDF variables.
      ! https://docs.unidata.ucar.edu/netcdf-fortran/current/f90-variables.html
      call define_real_var(ncids%ncid, 'rates_coeff', [ncids%cdims%reactions, ncids%cdims%spatial, ncids%cdims%time], &
                           ncids%vars%rates_coeff)

      call define_real_var(ncids%ncid, 'abundances', [ncids%cdims%species, ncids%cdims%spatial, ncids%cdims%time], &
                           ncids%vars%abundances)

      call define_real_var(ncids%ncid, 'elemental_abundances', [ncids%cdims%elemental_species, ncids%cdims%spatial, ncids%cdims%time], &
                           ncids%vars%elemental_abundances)

   end subroutine define_variables

   subroutine fill_network_group()
      use netcdf, only: nf90_put_var

      use global_variables, only: MAX_PRODUCTS, MAX_REACTANTS, REACTION_COMPOUNDS_ID, REACTION_TYPE, RATE_FORMULA, REACTION_ID
      use global_variables, only: elemental_mass

      character(LEN=11), dimension(MAX_REACTANTS) :: reactants_default
      character(LEN=11), dimension(MAX_PRODUCTS) :: products_default
      integer :: i

      do i = 1, MAX_REACTANTS
         write (reactants_default(i), '(A,I0)') 'reactant ', i
      end do

      do i = 1, MAX_PRODUCTS
         write (products_default(i), '(A,I0)') 'product ', i
      end do

      ! Fill coordinates
      call fill_dataset_strings(ncids%network%ncid, ncids%cvars%reactants, reactants_default)
      call fill_dataset_strings(ncids%network%ncid, ncids%cvars%products, products_default)

      ! Fill `elemental_mass`
      call check(nf90_put_var(ncids%network%ncid, ncids%network%elemental_mass, elemental_mass))

      ! Fill reactions
      call check(nf90_put_var(ncids%network%ncid, ncids%network%reaction_reactants, &
                              REACTION_COMPOUNDS_ID(1:MAX_REACTANTS, :)))
      call check(nf90_put_var(ncids%network%ncid, ncids%network%reaction_products, &
                              REACTION_COMPOUNDS_ID(MAX_REACTANTS + 1:MAX_REACTANTS + MAX_PRODUCTS, :)))
      call check(nf90_put_var(ncids%network%ncid, ncids%network%reaction_type, REACTION_TYPE))
      call check(nf90_put_var(ncids%network%ncid, ncids%network%reaction_formula, RATE_FORMULA))
      call check(nf90_put_var(ncids%network%ncid, ncids%network%reaction_id, REACTION_ID))
   end subroutine fill_network_group

   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   ! DESCRIPTION:
   !> @brief Close netcdf file by id.
   !
   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   subroutine close_netcdf()
      use netcdf, only: nf90_close

      call check(nf90_close(ncids%ncid))
   end subroutine close_netcdf

   subroutine write_current_rates(index)
      use global_variables
      use netcdf, only: nf90_put_var

      ! Input
      integer, intent(in) :: index !<[in] The reference index of the current output

      call check(nf90_put_var(ncids%ncid, ncids%vars%rates_coeff, &
                              reaction_rates_1D, &
                              start=[1, 1, index], &
                              count=[nb_reactions, spatial_resolution, 1]))
   end subroutine write_current_rates

   subroutine write_current_output(index)
      use global_variables
      use netcdf, only: nf90_put_var

      ! Input
      integer, intent(in) :: index !<[in] The reference index of the current output

      ! Fill the variables
      call check(nf90_put_var(ncids%ncid, ncids%cvars%time, current_time, start=[index]))

      call check(nf90_put_var(ncids%physical_parameters%ncid, ncids%physical_parameters%gas_temperature, gas_temperature, start=[1, index], &
                              count=[spatial_resolution, 1]))
      call check(nf90_put_var(ncids%physical_parameters%ncid, ncids%physical_parameters%dust_temperature, dust_temperature, start=[1, index], &
                              count=[spatial_resolution, 1]))
      call check(nf90_put_var(ncids%physical_parameters%ncid, ncids%physical_parameters%H_number_density, H_number_density, start=[1, index], &
                              count=[spatial_resolution, 1]))
      call check(nf90_put_var(ncids%physical_parameters%ncid, ncids%physical_parameters%visual_extinction, visual_extinction, start=[1, index], &
                              count=[spatial_resolution, 1]))
      call check(nf90_put_var(ncids%physical_parameters%ncid, ncids%physical_parameters%CR_IONISATION_RATE_1D, CR_IONISATION_RATE_1D, start=[1, index], &
                              count=[spatial_resolution, 1]))

      call check(nf90_put_var(ncids%ncid, ncids%vars%abundances, abundances, start=[1, 1, index], &
                              count=[nb_species, spatial_resolution, 1]))

      call check(nf90_put_var(ncids%ncid, ncids%vars%elemental_abundances, elemental_abundance_s, start=[1, 1, index], &
                              count=[NB_PRIME_ELEMENTS, spatial_resolution, 1]))

   end subroutine write_current_output

   subroutine write_H2_CO_col_dens(index)
      use global_variables
      use netcdf

      ! Input
      integer, intent(in) :: index !<[in] The reference index of the current output

      call check(nf90_put_var(ncids%physical_parameters%ncid, ncids%physical_parameters%col_dens, NH_z, start=[1, 1, index], count=[1, spatial_resolution, 1]))
      call check(nf90_put_var(ncids%physical_parameters%ncid, ncids%physical_parameters%col_dens, NH2_z, start=[2, 1, index], count=[1, spatial_resolution, 1]))
      call check(nf90_put_var(ncids%physical_parameters%ncid, ncids%physical_parameters%col_dens, NCO_z, start=[3, 1, index], count=[1, spatial_resolution, 1]))
      call check(nf90_put_var(ncids%physical_parameters%ncid, ncids%physical_parameters%col_dens, NN2_z, start=[4, 1, index], count=[1, spatial_resolution, 1]))
   end subroutine write_H2_CO_col_dens

   ! Internal function to manage netcdf status code.
   subroutine check(istatus)
      use netcdf, only: nf90_noerr, nf90_strerror
      integer, intent(in) :: istatus
      if (istatus /= nf90_noerr) then
         write (*, *) istatus, ":", trim(adjustl(nf90_strerror(istatus)))
         error stop
      end if
   end subroutine check

   pure function fstring_to_carray(string_f03) result(array_c)
      ! > This function take a fortran string a make it a c-string, performing trimming.
      ! > Used valgrind to check that `transfer` does not do invalid read or write.
      use, intrinsic :: iso_c_binding, only: c_char, c_null_char

      character(len=*), intent(in) :: string_f03
      character(kind=c_char) :: array_c(len_trim(string_f03) + 1)
      integer :: l

      l = size(array_c)

      array_c = transfer(source=string_f03, mold=array_c, size=l - 1)
      array_c(l) = c_null_char
   end function fstring_to_carray

   subroutine fill_dataset_strings(ncid, varid, array_strings)
      use netcdf, only: nf90_put_var

      integer, intent(in) :: ncid
      integer, intent(in) :: varid
      character(len=*), dimension(:), intent(in) :: array_strings

      integer :: start(2), count(2)
      integer :: i

      integer :: nb_string

      nb_string = size(array_strings)

      count = [20, 1] ! Represent the length of one string, will be set to the actual length to prevent garbage.
      start = [1, 1]

      do i = 1, nb_string
         start(2) = i
         count(1) = len_trim(array_strings(i))

         call check(nf90_put_var(ncid=ncid, varid=varid, start=start, count=count, &
                                 values=fstring_to_carray(array_strings(i))))
      end do

   end subroutine fill_dataset_strings

   subroutine define_real_var(ncid, name, dims, varid, units)
      ! > Define a netcdf variable storing real values.
      use netcdf, only: nf90_put_att, nf90_def_var

      integer, intent(in) :: ncid

      character(*), intent(in) :: name
      integer, intent(in) :: dims(:)
      integer, intent(out) :: varid

      character(*), intent(in), optional :: units

      call check(nf90_def_var(ncid, name, NF90_FP, dims, varid))

      !< Add units to variable
      if (present(units)) call check(nf90_put_att(ncid, varid, 'units', units))

   end subroutine define_real_var

   subroutine fill_dataset_reactions_str(ncid, varid)
      use global_variables, only: REACTION_STR_LEN, nb_reactions, REACTION_COMPOUNDS_NAMES, REACTION_ID
      ! This function create a string representation of each reaction.
      use netcdf, only: nf90_put_var

      integer, intent(in) :: ncid
      integer, intent(in) :: varid

      integer :: start(2), count(2)
      integer :: i

      character(len=REACTION_STR_LEN) :: reaction_str
      character(len=39) :: reactant_str
      character(len=67) :: product_str
      character(len=5) :: reaction_id_str
      character(len=5) :: reaction_idx_str

      count = [REACTION_STR_LEN, 1] ! Represent the length of one string, will be set to the actual length to prevent garbage.
      start = [1, 1]

      do i = 1, nb_reactions
         if (REACTION_COMPOUNDS_NAMES(2, i) == '') then
            reactant_str = trim(REACTION_COMPOUNDS_NAMES(1, i))
         else if (REACTION_COMPOUNDS_NAMES(3, i) == '') then
            reactant_str = trim(REACTION_COMPOUNDS_NAMES(1, i))//' + ' &
                           //trim(REACTION_COMPOUNDS_NAMES(2, i))
         else
            reactant_str = trim(REACTION_COMPOUNDS_NAMES(1, i))//' + ' &
                           //trim(REACTION_COMPOUNDS_NAMES(2, i))//' + ' &
                           //trim(REACTION_COMPOUNDS_NAMES(3, i))
         end if

         if (REACTION_COMPOUNDS_NAMES(5, i) == '') then
            product_str = trim(REACTION_COMPOUNDS_NAMES(4, i))
         else if (REACTION_COMPOUNDS_NAMES(6, i) == '') then
            product_str = trim(REACTION_COMPOUNDS_NAMES(4, i))//' + ' &
                          //trim(REACTION_COMPOUNDS_NAMES(5, i))
         else if (REACTION_COMPOUNDS_NAMES(7, i) == '') then
            product_str = trim(REACTION_COMPOUNDS_NAMES(4, i))//' + ' &
                          //trim(REACTION_COMPOUNDS_NAMES(5, i))//' + ' &
                          //trim(REACTION_COMPOUNDS_NAMES(6, i))
         else if (REACTION_COMPOUNDS_NAMES(8, i) == '') then
            product_str = trim(REACTION_COMPOUNDS_NAMES(4, i))//' + ' &
                          //trim(REACTION_COMPOUNDS_NAMES(5, i))//' + ' &
                          //trim(REACTION_COMPOUNDS_NAMES(6, i))//' + ' &
                          //trim(REACTION_COMPOUNDS_NAMES(7, i))
         else
            product_str = trim(REACTION_COMPOUNDS_NAMES(4, i))//' + ' &
                          //trim(REACTION_COMPOUNDS_NAMES(5, i))//' + ' &
                          //trim(REACTION_COMPOUNDS_NAMES(6, i))//' + ' &
                          //trim(REACTION_COMPOUNDS_NAMES(7, i))//' + ' &
                          //trim(REACTION_COMPOUNDS_NAMES(8, i))
         end if

         write (reaction_id_str, '(I0)') REACTION_ID(i)
         write (reaction_idx_str, '(I0)') i

         reaction_str = trim(reactant_str)//' -> '//trim(product_str)//' ['//trim(reaction_id_str)//']'//'('//trim(reaction_idx_str)//')'

         start(2) = i
         count(1) = len_trim(reaction_str)

         call check(nf90_put_var(ncid=ncid, varid=varid, start=start, count=count, &
                                 values=fstring_to_carray(reaction_str)))
      end do

   end subroutine fill_dataset_reactions_str

end module nautilus_netcdf_io
