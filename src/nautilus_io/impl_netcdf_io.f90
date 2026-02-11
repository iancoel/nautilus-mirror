!******************************************************************************
! MODULE: nautilus_netcdf_io
!******************************************************************************
!
! DESCRIPTION:
!> @brief Implement write calls a single netcdf file.
!
!******************************************************************************

module nautilus_netcdf_io
   implicit none(type, external)
   private

   type nautilus_output_shape
      ! This struct store the shape of the outputs.
      integer :: nb_outputs = 64 ! Number of timesteps.
      integer :: nb_spatial = 1 ! Number of spatial point.
      integer :: nb_species = 1094 ! Number of species.
      integer :: nb_reactions = 13112 ! Number of reactions.
      integer :: nb_elemental_species = 13 ! Number of elemental species.
      integer :: nb_mol_column_density = 4
   end type nautilus_output_shape

   public nautilus_output_shape, init_netcdf, write_current_rates, write_current_output, write_H2_CO_col_dens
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

   pure function fstring_to_carray(string_f03) result(array_c)
      ! > This function take a fortran string a make it a c-string, performing triming.
      ! > Used valgrind to check that `transfer` does not do ivlaid read or write.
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

   subroutine init_netcdf(filename, shapes)
      use, intrinsic :: iso_fortran_env, only: fp => real64
      use netcdf, only: NF90_FP => NF90_DOUBLE

      use netcdf, only: nf90_netcdf4, nf90_create, nf90_enddef, nf90_close
      use netcdf, only: NF90_INT, NF90_STRING, NF90_CHAR
      use netcdf, only: nf90_put_att, nf90_def_var, nf90_def_dim
      use netcdf, only: nf90_def_var_fill, nf90_nofill, nf90_fill
      use netcdf, only: nf90_put_var, nf90_inq_varid

      use global_variables, only: elemental_mass, grid_sample, species_name, element_name, REACTION_ID, is_3_phase

      ! Arguments
      character(len=*), intent(in) :: filename
      type(nautilus_output_shape), intent(in) :: shapes

      ! `id` for the netcdf file.
      integer :: ncid
      ! `id` for the dimensions.
      integer :: dimid_time, dimid_spatial, dimid_species, dimid_reactions, dimid_mol_column_density, &
                 dimid_mol_column_density_len, dimid_elemental_species
      integer :: dimid__str_11, dimid__str_20
      ! `id` for the coordinates.
      integer :: varid_time, varid_spatial, varid_species, varid_reactions, varid_mol_column_density, &
                 varid_elemental_species

      integer :: varid

      integer :: shared_dims(2)

      real(fp) :: default_fill_value
      character(LEN=20), dimension(4) :: mol_column_density_default

      default_fill_value = -1.

      mol_column_density_default(1) = "H_column_density"
      mol_column_density_default(2) = "H2_column_density"
      mol_column_density_default(3) = "CO_column_density"
      mol_column_density_default(4) = "N2_column_density"

      ! Open the file setting `ncid`.
      call check(nf90_create(filename, nf90_netcdf4, ncid))

      ! Create the dimensions
      call check(nf90_def_dim(ncid=ncid, name='time', len=shapes%nb_outputs, dimid=dimid_time))
      call check(nf90_def_dim(ncid, 'spatial', shapes%nb_spatial, dimid_spatial))
      call check(nf90_def_dim(ncid, 'species', shapes%nb_species, dimid_species))
      call check(nf90_def_dim(ncid, 'reactions', shapes%nb_reactions, dimid_reactions))
      call check(nf90_def_dim(ncid, 'mol_column_density', shapes%nb_mol_column_density, dimid_mol_column_density))
      call check(nf90_def_dim(ncid, 'elemental_species', shapes%nb_elemental_species, dimid_elemental_species))

      ! Patch for unsupported NF90_STRING.
      call check(nf90_def_dim(ncid, '__str_11', 11, dimid__str_11))
      call check(nf90_def_dim(ncid, '__str_20', 20, dimid__str_20))

      ! Create the coordinate variables.
      call check(nf90_def_var(ncid=ncid, name='time', xtype=NF90_FP, dimids=dimid_time, varid=varid_time))
      call check(nf90_def_var(ncid, 'spatial', NF90_FP, dimid_spatial, varid_spatial))
      call check(nf90_def_var(ncid, 'reactions', NF90_INT, dimid_reactions, varid_reactions))

      ! String coordinates
      call check(nf90_def_var(ncid, 'mol_column_density', NF90_CHAR, [dimid__str_20, dimid_mol_column_density], &
                              varid_mol_column_density))
      call check(nf90_def_var(ncid, 'species', NF90_CHAR, [dimid__str_11, dimid_species], varid_species))
      call check(nf90_def_var(ncid, 'elemental_species', NF90_CHAR, [dimid__str_11, dimid_elemental_species], &
                              varid_elemental_species))

      ! Allow xarray to treat the string as utf-8. No more b''-strings.
      call check(nf90_put_att(ncid, varid_mol_column_density, '_Encoding', 'UTF-8'))
      call check(nf90_put_att(ncid, varid_species, '_Encoding', 'UTF-8'))
      call check(nf90_put_att(ncid, varid_elemental_species, '_Encoding', 'UTF-8'))

      ! Set default value, disable filling
      call check(nf90_def_var_fill(ncid=ncid, varid=varid_time, no_fill=nf90_nofill, fill=0.))
      call check(nf90_def_var_fill(ncid, varid_spatial, nf90_fill, 0.))
      call check(nf90_def_var_fill(ncid, varid_species, nf90_nofill, 0))
      call check(nf90_def_var_fill(ncid, varid_reactions, nf90_nofill, 0))

      ! Assign units to the coordinate variables.
      ! Setting `''` or `' '` seem to not be supported.
      call check(nf90_put_att(ncid=ncid, varid=varid_time, name='units', values='s'))
      call check(nf90_put_att(ncid, varid_spatial, 'units', 'm'))
      ! call check(nf90_put_att(ncid, varid_species, 'units', ''))
      ! call check(nf90_put_att(ncid, varid_reactions, 'units', ''))
      ! call check(nf90_put_att(ncid, varid_mol_column_density, 'units', '' ))

      !  Create the netCDF variables.
      ! https://docs.unidata.ucar.edu/netcdf-fortran/current/f90-variables.html
      call check(nf90_def_var(ncid, 'rates', NF90_FP, &
                              [dimid_spatial, dimid_reactions, dimid_time], varid))
      call check(nf90_def_var_fill(ncid, varid, nf90_fill, default_fill_value))

      call check(nf90_def_var(ncid, 'abundances', NF90_FP, &
                              [dimid_species, dimid_spatial, dimid_time], varid))
      call check(nf90_def_var_fill(ncid, varid, nf90_fill, default_fill_value))

      shared_dims = [dimid_spatial, dimid_time]
      call check(nf90_def_var(ncid, 'gas_temperature', NF90_FP, shared_dims, varid))
      call check(nf90_put_att(ncid, varid, 'units', 'K'))
      call check(nf90_def_var_fill(ncid, varid, nf90_fill, default_fill_value))

      call check(nf90_def_var(ncid, 'dust_temperature', NF90_FP, shared_dims, varid))
      call check(nf90_put_att(ncid, varid, 'units', 'K'))
      call check(nf90_def_var_fill(ncid, varid, nf90_fill, default_fill_value))

      call check(nf90_def_var(ncid, 'H_number_density', NF90_FP, shared_dims, varid))
      call check(nf90_put_att(ncid, varid, 'units', '1/cm^3'))
      call check(nf90_def_var_fill(ncid, varid, nf90_fill, default_fill_value))

      call check(nf90_def_var(ncid, 'visual_extinction', NF90_FP, shared_dims, varid))
      call check(nf90_put_att(ncid, varid, 'units', 'mag'))
      call check(nf90_def_var_fill(ncid, varid, nf90_fill, default_fill_value))

      call check(nf90_def_var(ncid, 'CR_IONISATION_RATE_1D', NF90_FP, shared_dims, varid))
      call check(nf90_put_att(ncid, varid, 'units', 's-1'))
      call check(nf90_def_var_fill(ncid, varid, nf90_fill, default_fill_value))

      call check(nf90_def_var(ncid, 'col_dens', NF90_FP, &
                              [dimid_spatial, dimid_mol_column_density, dimid_time], varid))
      call check(nf90_put_att(ncid, varid, 'units', 'cm-2'))
      call check(nf90_def_var_fill(ncid, varid, nf90_fill, default_fill_value))

      call check(nf90_def_var(ncid, 'elemental_mass', NF90_FP, dimid_elemental_species, varid))
      call check(nf90_put_att(ncid, varid, 'units', 'AMU'))
      call check(nf90_def_var_fill(ncid, varid, nf90_fill, default_fill_value))

      if (is_3_phase /= 0) then
         call check(nf90_def_var(ncid, 'nb_surf_layer', NF90_FP, [dimid_time], varid))
         call check(nf90_def_var_fill(ncid, varid, nf90_fill, default_fill_value))

         call check(nf90_def_var(ncid, 'nb_mantle_layer', NF90_FP, [dimid_time], varid))
         call check(nf90_def_var_fill(ncid, varid, nf90_fill, default_fill_value))
      end if

      ! End definition
      call check(nf90_enddef(ncid))

      ! Fill Coordinates
      call check(nf90_put_var(ncid, varid_spatial, grid_sample))
      call check(nf90_put_var(ncid, varid_reactions, REACTION_ID))

      !! Improve when `NF90_STRING` work.
      call fill_dataset_strings(ncid, varid_species, species_name)
      call fill_dataset_strings(ncid, varid_elemental_species, element_name)
      call fill_dataset_strings(ncid, varid_mol_column_density, mol_column_density_default)

      ! Fill datas !
      ! Fill `elemental_mass`
      call check(nf90_inq_varid(ncid, 'elemental_mass', varid))
      call check(nf90_put_var(ncid, varid, elemental_mass))

      ! Close the file
      call check(nf90_close(ncid))
   end subroutine init_netcdf

   subroutine write_current_rates(index)
      use netcdf
      use global_variables

      ! Input
      integer, intent(in) :: index !<[in] The reference index of the current output

      integer :: ncid, varid
      integer :: start(3), count(3)

      call check(nf90_open(netcdf_filename, NF90_WRITE, ncid))
      call check(nf90_inq_varid(ncid, 'rates', varid))

      call check(nf90_put_var(ncid, varid, reaction_rates_1D, start=[1, 1, index], &
                              count=[spatial_resolution, nb_reactions, 1]))

      call check(nf90_close(ncid))
   end subroutine write_current_rates

   subroutine write_current_output(index)
      use netcdf
      use global_variables

      ! Input
      integer, intent(in) :: index !<[in] The reference index of the current output

      integer :: ncid
      integer :: varid_time
      integer :: varid_gas_temperature, varid_dust_temperature, varid_H_number_density, varid_visual_extinction, &
                 varid_CR_IONISATION_RATE_1D, varid_nb_surf_layer, varid_nb_mantle_layer
      integer :: varid_abundances

      call check(nf90_open(netcdf_filename, NF90_WRITE, ncid))

      ! Fetch varid for the variables
      call check(nf90_inq_varid(ncid, 'time', varid_time))

      call check(nf90_inq_varid(ncid, 'gas_temperature', varid_gas_temperature))
      call check(nf90_inq_varid(ncid, 'dust_temperature', varid_dust_temperature))
      call check(nf90_inq_varid(ncid, 'H_number_density', varid_H_number_density))
      call check(nf90_inq_varid(ncid, 'visual_extinction', varid_visual_extinction))
      call check(nf90_inq_varid(ncid, 'CR_IONISATION_RATE_1D', varid_CR_IONISATION_RATE_1D))

      call check(nf90_inq_varid(ncid, 'nb_surf_layer', varid_nb_surf_layer))
      call check(nf90_inq_varid(ncid, 'nb_mantle_layer', varid_nb_mantle_layer))

      call check(nf90_inq_varid(ncid, 'abundances', varid_abundances))

      ! Fill the variables
      call check(nf90_put_var(ncid, varid_time, current_time, start=[index]))

      call check(nf90_put_var(ncid, varid_gas_temperature, gas_temperature, start=[1, index], &
                              count=[spatial_resolution, 1]))
      call check(nf90_put_var(ncid, varid_dust_temperature, dust_temperature, start=[1, index], &
                              count=[spatial_resolution, 1]))
      call check(nf90_put_var(ncid, varid_H_number_density, H_number_density, start=[1, index], &
                              count=[spatial_resolution, 1]))
      call check(nf90_put_var(ncid, varid_visual_extinction, visual_extinction, start=[1, index], &
                              count=[spatial_resolution, 1]))
      call check(nf90_put_var(ncid, varid_CR_IONISATION_RATE_1D, CR_IONISATION_RATE_1D, start=[1, index], &
                              count=[spatial_resolution, 1]))

      call check(nf90_put_var(ncid, varid_nb_surf_layer, sumlaysurfsave, start=[index]))
      call check(nf90_put_var(ncid, varid_nb_mantle_layer, sumlaymantsave, start=[index]))

      call check(nf90_put_var(ncid, varid_abundances, abundances, start=[1, 1, index], &
                              count=[nb_species, spatial_resolution, 1]))

      call check(nf90_close(ncid))

   end subroutine write_current_output

   subroutine write_H2_CO_col_dens(index)
      use netcdf
      use global_variables

      ! Input
      integer, intent(in) :: index !<[in] The reference index of the current output

      integer :: ncid
      integer :: varid

      call check(nf90_open(netcdf_filename, NF90_WRITE, ncid))
      call check(nf90_inq_varid(ncid, 'col_dens', varid))

      call check(nf90_put_var(ncid, varid, NH_z, start=[1, 1, index], count=[spatial_resolution, 1, 1]))
      call check(nf90_put_var(ncid, varid, NH2_z, start=[1, 2, index], count=[spatial_resolution, 1, 1]))
      call check(nf90_put_var(ncid, varid, NCO_z, start=[1, 3, index], count=[spatial_resolution, 1, 1]))
      call check(nf90_put_var(ncid, varid, NN2_z, start=[1, 4, index], count=[spatial_resolution, 1, 1]))

      call check(nf90_close(ncid))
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
end module nautilus_netcdf_io
