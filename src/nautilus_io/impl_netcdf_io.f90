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
      integer :: str_11
      integer :: str_20
      integer :: str_reaction

      integer :: time
      integer :: spatial

      integer :: elemental_species
      integer :: reactants
      integer :: products

      integer :: species
      integer :: reactions

      integer :: mol_column_density
   end type nautilus_netcdf_coordinate_ids

   type nautilus_netcdf_var_ids
      ! `id` for the variables.
      integer :: elemental_mass

      integer :: reaction_reactants
      integer :: reaction_products
      integer :: reaction_type
      integer :: reaction_formula
      integer :: reaction_id

      integer :: gas_temperature
      integer :: dust_temperature

      integer :: H_number_density
      integer :: visual_extinction

      integer :: CR_IONISATION_RATE_1D

      integer :: nb_surf_layer
      integer :: nb_mantle_layer

      integer :: abundances
      integer :: rates
      integer :: col_dens

      integer :: reaction_fluxes
      integer :: species_production_rates
      integer :: species_destruction_rates
   end type nautilus_netcdf_var_ids

   type nautilus_netcdf_params_ids
      integer :: zetas
   end type nautilus_netcdf_params_ids

   type nautilus_netcdf_ids
      integer :: ncid
      integer :: network_ncid
      ! Coordinates dims/vars
      type(nautilus_netcdf_coordinate_ids) :: cdims
      type(nautilus_netcdf_coordinate_ids) :: cvars

      type(nautilus_netcdf_var_ids) :: vars

      type(nautilus_netcdf_params_ids) :: params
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
      use netcdf, only: nf90_netcdf4, nf90_create, nf90_enddef, nf90_def_grp, nf90_put_var
      use netcdf, only: nf90_put_var

      use global_variables, only: MAX_PRODUCTS, MAX_REACTANTS, REACTION_COMPOUNDS_ID, REACTION_TYPE, RATE_FORMULA, REACTION_ID
      use global_variables, only: elemental_mass, grid_sample, species_name, element_name

      ! Arguments
      character(len=*), intent(in) :: filename
      type(nautilus_output_shape), intent(in) :: shapes

      ! `id` for the coordinates.
      integer :: i

      real(fp) :: default_fill_value
      character(LEN=20), dimension(4) :: mol_column_density_default

      character(LEN=11), dimension(MAX_REACTANTS) :: reactants_default
      character(LEN=11), dimension(MAX_PRODUCTS) :: products_default

      default_fill_value = -1.

      ! Values for coordinates
      mol_column_density_default(1) = "H_column_density"
      mol_column_density_default(2) = "H2_column_density"
      mol_column_density_default(3) = "CO_column_density"
      mol_column_density_default(4) = "N2_column_density"

      do i = 1, MAX_REACTANTS
         write (reactants_default(i), '(A,I0)') 'reactant ', i
      end do

      do i = 1, MAX_PRODUCTS
         write (products_default(i), '(A,I0)') 'product ', i
      end do

      ! Open the file setting `ncid`.
      call check(nf90_create(filename, nf90_netcdf4, ncids%ncid))
      ! Define mode by default:

      ! Create group for network
      call check(nf90_def_grp(ncids%ncid, 'network', ncids%network_ncid))
      ! Create netcdf dimension
      call create_dimensions(shapes)
      ! Create variable aassociated to dimensions
      call define_coordinates()
      ! Create variable for variables we want to store
      call define_variables(shapes)
      ! Insert metadata
      call insert_metadata()

      ! End definition
      call check(nf90_enddef(ncids%ncid))

      ! Write metadata
      call write_metadata()
      ! Fill Coordinates
      call check(nf90_put_var(ncids%ncid, ncids%cvars%spatial, grid_sample))
      !! Improve when `NF90_STRING` work.
      call fill_dataset_strings(ncids%ncid, ncids%cvars%species, species_name)
      call fill_dataset_strings(ncids%ncid, ncids%cvars%elemental_species, element_name)
      call fill_dataset_strings(ncids%ncid, ncids%cvars%mol_column_density, mol_column_density_default)
      call fill_dataset_strings(ncids%network_ncid, ncids%cvars%reactants, reactants_default)
      call fill_dataset_strings(ncids%network_ncid, ncids%cvars%products, products_default)

      call fill_dataset_reactions_str(ncids%ncid, ncids%cvars%reactions)

      ! Fill datas

      ! Fill `elemental_mass`
      call check(nf90_put_var(ncids%ncid, ncids%vars%elemental_mass, elemental_mass))

      ! Fill reactions
      call check(nf90_put_var(ncids%network_ncid, ncids%vars%reaction_reactants, &
                              REACTION_COMPOUNDS_ID(1:MAX_REACTANTS, :)))
      call check(nf90_put_var(ncids%network_ncid, ncids%vars%reaction_products, &
                              REACTION_COMPOUNDS_ID(MAX_REACTANTS + 1:MAX_REACTANTS + MAX_PRODUCTS, :)))
      call check(nf90_put_var(ncids%network_ncid, ncids%vars%reaction_type, REACTION_TYPE))
      call check(nf90_put_var(ncids%network_ncid, ncids%vars%reaction_formula, RATE_FORMULA))
      call check(nf90_put_var(ncids%network_ncid, ncids%vars%reaction_id, REACTION_ID))
   end subroutine init_netcdf

   subroutine create_dimensions(shapes)
      use netcdf, only: nf90_def_dim
      use global_variables, only: MAX_REACTANTS, MAX_PRODUCTS, REACTION_STR_LEN

      type(nautilus_output_shape), intent(in) :: shapes

      ! Create the dimensions
      call check(nf90_def_dim(ncid=ncids%ncid, name='time', len=shapes%nb_outputs, dimid=ncids%cdims%time))
      call check(nf90_def_dim(ncids%ncid, 'spatial', shapes%nb_spatial, ncids%cdims%spatial))
      call check(nf90_def_dim(ncids%ncid, 'species', shapes%nb_species, ncids%cdims%species))
      call check(nf90_def_dim(ncids%ncid, 'reactions', shapes%nb_reactions, ncids%cdims%reactions))
      call check(nf90_def_dim(ncids%ncid, 'mol_column_density', shapes%nb_mol_column_density, ncids%cdims%mol_column_density))
      call check(nf90_def_dim(ncids%ncid, 'elemental_species', shapes%nb_elemental_species, ncids%cdims%elemental_species))

      ! Create network dimensions
      call check(nf90_def_dim(ncids%network_ncid, 'reactants', MAX_REACTANTS, ncids%cdims%reactants))
      call check(nf90_def_dim(ncids%network_ncid, 'products', MAX_PRODUCTS, ncids%cdims%products))

      ! Patch for unsupported NF90_STRING.
      call check(nf90_def_dim(ncids%ncid, '__str_11', 11, ncids%cdims%str_11))
      call check(nf90_def_dim(ncids%ncid, '__str_20', 20, ncids%cdims%str_20))
      call check(nf90_def_dim(ncids%ncid, '__str_reaction', REACTION_STR_LEN, ncids%cdims%str_reaction))
   end subroutine create_dimensions

   subroutine define_coordinates()
      use netcdf, only: nf90_def_var, nf90_put_att, nf90_def_var_deflate
      use netcdf, only: NF90_INT, NF90_CHAR, NF90_FP => NF90_DOUBLE

      ! Create the coordinate variables.
      call check(nf90_def_var(ncid=ncids%ncid, name='time', xtype=NF90_FP, dimids=[ncids%cdims%time], varid=ncids%cvars%time))
      call check(nf90_def_var(ncids%ncid, 'spatial', NF90_FP, [ncids%cdims%spatial], ncids%cvars%spatial))

      ! String coordinates
      call check(nf90_def_var(ncids%ncid, 'mol_column_density', NF90_CHAR, &
                              [ncids%cdims%str_20, ncids%cdims%mol_column_density], &
                              ncids%cvars%mol_column_density))
      call check(nf90_def_var(ncids%ncid, 'species', NF90_CHAR, &
                              [ncids%cdims%str_11, ncids%cdims%species], ncids%cvars%species))
      call check(nf90_def_var(ncids%ncid, 'elemental_species', NF90_CHAR, &
                              [ncids%cdims%str_11, ncids%cdims%elemental_species], &
                              ncids%cvars%elemental_species))

      call check(nf90_def_var(ncids%ncid, 'reactions', NF90_CHAR, [ncids%cdims%str_reaction, ncids%cdims%reactions], ncids%cvars%reactions))
      call check(nf90_def_var_deflate(ncids%ncid, ncids%cvars%reactions, shuffle=1, deflate=1, deflate_level=4))

      call check(nf90_def_var(ncids%network_ncid, 'reactants', NF90_CHAR, &
                              [ncids%cdims%str_11, ncids%cdims%reactants], &
                              ncids%cvars%reactants))
      call check(nf90_def_var(ncids%network_ncid, 'products', NF90_CHAR, &
                              [ncids%cdims%str_11, ncids%cdims%products], &
                              ncids%cvars%products))

      ! Allow xarray to treat the string as utf-8. No more b''-strings.
      call check(nf90_put_att(ncids%ncid, ncids%cvars%mol_column_density, '_Encoding', 'UTF-8'))
      call check(nf90_put_att(ncids%ncid, ncids%cvars%species, '_Encoding', 'UTF-8'))
      call check(nf90_put_att(ncids%ncid, ncids%cvars%elemental_species, '_Encoding', 'UTF-8'))
      call check(nf90_put_att(ncids%ncid, ncids%cvars%reactions, '_Encoding', 'UTF-8'))

      call check(nf90_put_att(ncids%network_ncid, ncids%cvars%reactants, '_Encoding', 'UTF-8'))
      call check(nf90_put_att(ncids%network_ncid, ncids%cvars%products, '_Encoding', 'UTF-8'))

      ! Assign units to the coordinate variables.
      ! Setting `''` or `' '` seem to not be supported.
      call check(nf90_put_att(ncid=ncids%ncid, varid=ncids%cvars%time, name='units', values='s'))
      call check(nf90_put_att(ncids%ncid, ncids%cvars%spatial, 'units', 'cm'))
      ! call check(nf90_put_att(ncid, varid_species, 'units', ''))
      ! call check(nf90_put_att(ncid, varid_reactions, 'units', ''))
      ! call check(nf90_put_att(ncid, varid_mol_column_density, 'units', '' ))
   end subroutine define_coordinates

   subroutine define_variables(shapes)
      use netcdf, only: nf90_def_var, nf90_def_var_chunking, nf90_def_var_deflate, nf90_put_att
      use netcdf, only: NF90_INT, NF90_CHUNKED
      use global_variables, only: is_3_phase

      type(nautilus_output_shape), intent(in) :: shapes

      integer :: shared_dims(2)

      !  Create the netCDF variables.
      ! https://docs.unidata.ucar.edu/netcdf-fortran/current/f90-variables.html
      call define_real_var(ncids%ncid, 'rates', [ncids%cdims%spatial, ncids%cdims%reactions, ncids%cdims%time], &
                           ncids%vars%rates)

      call define_real_var(ncids%ncid, 'abundances', [ncids%cdims%species, ncids%cdims%spatial, ncids%cdims%time], &
                           ncids%vars%abundances)

      shared_dims = [ncids%cdims%spatial, ncids%cdims%time]

      call define_real_var(ncids%ncid, 'gas_temperature', shared_dims, ncids%vars%gas_temperature, units='K')
      call define_real_var(ncids%ncid, 'dust_temperature', shared_dims, ncids%vars%dust_temperature, units='K')
      call define_real_var(ncids%ncid, 'H_number_density', shared_dims, ncids%vars%H_number_density, units='part/cm^3')
      call define_real_var(ncids%ncid, 'visual_extinction', shared_dims, ncids%vars%visual_extinction, units='mag')
      call define_real_var(ncids%ncid, 'CR_IONISATION_RATE_1D', shared_dims, ncids%vars%CR_IONISATION_RATE_1D, units='s-1')

      call define_real_var(ncids%ncid, 'col_dens', &
                           [ncids%cdims%spatial, ncids%cdims%mol_column_density, ncids%cdims%time], &
                           ncids%vars%col_dens, units='cm-2')

      call define_real_var(ncids%ncid, 'elemental_mass', &
                           [ncids%cdims%elemental_species], &
                           ncids%vars%elemental_mass, units='AMU')

      if (is_3_phase /= 0) then
         call define_real_var(ncids%ncid, 'nb_surf_layer', [ncids%cdims%time], ncids%vars%nb_surf_layer)
         call define_real_var(ncids%ncid, 'nb_mantle_layer', [ncids%cdims%time], ncids%vars%nb_mantle_layer)
      end if

      ! Chemistry network
      call check(nf90_def_var(ncids%network_ncid, 'reaction_reactants', NF90_INT, &
                              [ncids%cdims%reactants, ncids%cdims%reactions], &
                              ncids%vars%reaction_reactants))

      call check(nf90_def_var(ncids%network_ncid, 'reaction_products', NF90_INT, &
                              [ncids%cdims%products, ncids%cdims%reactions], &
                              ncids%vars%reaction_products))
      call check(nf90_def_var(ncids%network_ncid, 'reaction_type', NF90_INT, [ncids%cdims%reactions], ncids%vars%reaction_type))
      call check(nf90_def_var(ncids%network_ncid, 'reaction_formula', NF90_INT, [ncids%cdims%reactions], ncids%vars%reaction_formula))
      call check(nf90_def_var(ncids%network_ncid, 'reaction_id', NF90_INT, [ncids%cdims%reactions], ncids%vars%reaction_id))

      ! For nautilus_rates
      call define_real_var(ncids%ncid, 'reaction_fluxes', [ncids%cdims%spatial, ncids%cdims%time, ncids%cdims%reactions], ncids%vars%reaction_fluxes)
      call define_real_var(ncids%ncid, 'species_destruction_rates', &
                           [ncids%cdims%spatial, ncids%cdims%time, ncids%cdims%reactions, ncids%cdims%species], &
                           ncids%vars%species_destruction_rates)
      call define_real_var(ncids%ncid, 'species_production_rates', &
                           [ncids%cdims%spatial, ncids%cdims%time, ncids%cdims%reactions, ncids%cdims%species], &
                           ncids%vars%species_production_rates)

      call check(nf90_put_att(ncids%ncid, ncids%vars%reaction_fluxes, '_FillValue', 0.d0))
      call check(nf90_put_att(ncids%ncid, ncids%vars%species_destruction_rates, '_FillValue', 0.d0))
      call check(nf90_put_att(ncids%ncid, ncids%vars%species_production_rates, '_FillValue', 0.d0))

      call check(nf90_def_var_chunking(ncids%ncid, ncids%vars%reaction_fluxes, NF90_CHUNKED, [shapes%nb_spatial, shapes%nb_outputs, 1]))
      call check(nf90_def_var_chunking(ncids%ncid, ncids%vars%species_destruction_rates, NF90_CHUNKED, [shapes%nb_spatial, shapes%nb_outputs, shapes%nb_reactions, 1]))
      call check(nf90_def_var_chunking(ncids%ncid, ncids%vars%species_production_rates, NF90_CHUNKED, [shapes%nb_spatial, shapes%nb_outputs, shapes%nb_reactions, 1]))

      call check(nf90_def_var_deflate(ncids%ncid, ncids%vars%reaction_fluxes, shuffle=1, deflate=1, deflate_level=4))
      call check(nf90_def_var_deflate(ncids%ncid, ncids%vars%species_destruction_rates, shuffle=1, deflate=1, deflate_level=4))
      call check(nf90_def_var_deflate(ncids%ncid, ncids%vars%species_production_rates, shuffle=1, deflate=1, deflate_level=4))

   end subroutine define_variables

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
      use netcdf, only: nf90_put_var
      use global_variables

      ! Input
      integer, intent(in) :: index !<[in] The reference index of the current output

      call check(nf90_put_var(ncids%ncid, ncids%vars%rates, &
                              reaction_rates_1D, &
                              start=[1, 1, index], &
                              count=[spatial_resolution, nb_reactions, 1]))
   end subroutine write_current_rates

   subroutine write_current_output(index)
      use netcdf, only: nf90_put_var
      use global_variables

      ! Input
      integer, intent(in) :: index !<[in] The reference index of the current output

      ! Fill the variables
      call check(nf90_put_var(ncids%ncid, ncids%cvars%time, current_time, start=[index]))

      call check(nf90_put_var(ncids%ncid, ncids%vars%gas_temperature, gas_temperature, start=[1, index], &
                              count=[spatial_resolution, 1]))
      call check(nf90_put_var(ncids%ncid, ncids%vars%dust_temperature, dust_temperature, start=[1, index], &
                              count=[spatial_resolution, 1]))
      call check(nf90_put_var(ncids%ncid, ncids%vars%H_number_density, H_number_density, start=[1, index], &
                              count=[spatial_resolution, 1]))
      call check(nf90_put_var(ncids%ncid, ncids%vars%visual_extinction, visual_extinction, start=[1, index], &
                              count=[spatial_resolution, 1]))
      call check(nf90_put_var(ncids%ncid, ncids%vars%CR_IONISATION_RATE_1D, CR_IONISATION_RATE_1D, start=[1, index], &
                              count=[spatial_resolution, 1]))

      call check(nf90_put_var(ncids%ncid, ncids%vars%nb_surf_layer, sumlaysurfsave, start=[index]))
      call check(nf90_put_var(ncids%ncid, ncids%vars%nb_mantle_layer, sumlaymantsave, start=[index]))

      call check(nf90_put_var(ncids%ncid, ncids%vars%abundances, abundances, start=[1, 1, index], &
                              count=[nb_species, spatial_resolution, 1]))

   end subroutine write_current_output

   subroutine write_H2_CO_col_dens(index)
      use netcdf
      use global_variables

      ! Input
      integer, intent(in) :: index !<[in] The reference index of the current output

      call check(nf90_put_var(ncids%ncid, ncids%vars%col_dens, NH_z, start=[1, 1, index], count=[spatial_resolution, 1, 1]))
      call check(nf90_put_var(ncids%ncid, ncids%vars%col_dens, NH2_z, start=[1, 2, index], count=[spatial_resolution, 1, 1]))
      call check(nf90_put_var(ncids%ncid, ncids%vars%col_dens, NCO_z, start=[1, 3, index], count=[spatial_resolution, 1, 1]))
      call check(nf90_put_var(ncids%ncid, ncids%vars%col_dens, NN2_z, start=[1, 4, index], count=[spatial_resolution, 1, 1]))
   end subroutine write_H2_CO_col_dens

   ! Internal function to manage netcdf status code.
   subroutine check(istatus)
      use netcdf, only: nf90_noerr, nf90_strerror
      integer, intent(IN) :: istatus
      if (istatus /= nf90_noerr) then
         write (*, *) istatus, ":", trim(adjustl(nf90_strerror(istatus)))
         error stop
      end if
   end subroutine check

   pure function fstring_to_carray(string_f03) result(array_c)
      ! > This function take a fortran string a make it a c-string, performing triming.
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

      if (present(units)) call check(nf90_put_att(ncid, varid, 'units', units))

   end subroutine define_real_var

   subroutine insert_metadata()
      use netcdf
      ! integer :: zeta_dimid

      !      call check(nf90_def_dim(ncids%ncid, 'zetas', 1, zeta_dimid))

      !      call check(nf90_def_var(ncids%ncid, 'zetas', NF90_FP, dimids=[zeta_dimid], varid=ncids%params%zetas))
      !      call check(nf90_put_att(ncids%ncid, ncids%params%zetas, 'axis', 'parameter'))

   end subroutine insert_metadata

   subroutine write_metadata()
      use netcdf
      ! integer :: dimid

      !      call check(nf90_put_var(ncids%ncid, ncids%params%zetas, metadata%zetas))
   end subroutine write_metadata

   subroutine fill_dataset_reactions_str(ncid, varid)
      use netcdf, only: nf90_put_var
      use global_variables, only: REACTION_STR_LEN, nb_reactions, REACTION_COMPOUNDS_NAMES, REACTION_ID

      integer, intent(in) :: ncid
      integer, intent(in) :: varid

      integer :: start(2), count(2)
      integer :: i

      character(len=REACTION_STR_LEN) :: reaction_str
      character(len=39) :: reactant_str
      character(len=67) :: product_str
      character(len=5) :: reaction_id_str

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
         reaction_str = trim(reactant_str)//' -> '//trim(product_str)//' ['//trim(reaction_id_str)//']'

         start(2) = i
         count(1) = len_trim(reaction_str)

         call check(nf90_put_var(ncid=ncid, varid=varid, start=start, count=count, &
                                 values=fstring_to_carray(reaction_str)))
      end do

   end subroutine fill_dataset_reactions_str

end module nautilus_netcdf_io
