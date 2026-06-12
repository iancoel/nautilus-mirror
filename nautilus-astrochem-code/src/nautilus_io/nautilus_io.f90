!******************************************************************************
! MODULE: nautilus_io
!******************************************************************************
!
! DESCRIPTION:
!> @brief Dispatch write calls to their implementation couterparts.
!
!******************************************************************************

module nautilus_io
   implicit none(type, external)

   public
contains
   subroutine init_output()
      !< This subroutine initialize the ouptut backend
      use global_variables
      use nautilus_netcdf_io, only: init_netcdf, close_netcdf, nautilus_output_shape
      type(nautilus_output_shape) :: output_shape

      if (enable_netcdf_support) then
         output_shape = nautilus_output_shape(NB_OUTPUTS, spatial_resolution, nb_species, nb_reactions, NB_PRIME_ELEMENTS)
         call init_netcdf(filename=netcdf_filename, shapes=output_shape)
      end if
   end subroutine init_output

   subroutine close_output()
      use global_variables, only: enable_netcdf_support
      !< This subroutine close the ouptut backend
      use nautilus_netcdf_io, only: close_netcdf

      if (enable_netcdf_support) call close_netcdf()
   end subroutine close_output

   subroutine write_species()
      use, intrinsic :: iso_fortran_env, only: error_unit
      use global_variables, only: enable_netcdf_support
      use nautilus_default_io, only: write_species_txt => write_species

      if (.not. enable_netcdf_support) then
         call write_species_txt()
      else
         !         write(error_unit, *)'Warning: `write_species` not supported in netcdf mode.'
      end if
   end subroutine write_species

   subroutine write_elemental_abundances(filename, el_abundances)
      use, intrinsic :: iso_fortran_env, only: error_unit
      use global_variables, only: NB_PRIME_ELEMENTS, enable_netcdf_support
      use nautilus_default_io, only: write_elemental_abundances_txt => write_elemental_abundances
      use numerical_types
      ! Input
      character(len=*), intent(in) :: filename !< [in] the name of the output file
      real(double_precision), intent(in), dimension(NB_PRIME_ELEMENTS) :: el_abundances !< [in] Elemental abundances, either initial or current ones
      if (.not. enable_netcdf_support) then
         call write_elemental_abundances_txt(filename, el_abundances)
      else
         !         write(error_unit, *) 'Warning: `write_elemental_abundances` not supported in netcdf mode.'
      end if
   end subroutine write_elemental_abundances

   subroutine write_current_output(index)
      use global_variables

      use nautilus_default_io, only: write_current_output_txt => write_current_output
      use nautilus_netcdf_io, only: write_current_output_netcdf => write_current_output

      integer, intent(in) :: index !<[in] The reference index of the current output

      if (enable_netcdf_support) then
         call write_current_output_netcdf(index)
      else
         call write_current_output_txt(index)
      end if

   end subroutine write_current_output

   subroutine write_current_rates(index)
      use global_variables
      use nautilus_default_io, only: write_current_rates_txt => write_current_rates
      use nautilus_netcdf_io, only: write_current_rates_netcdf => write_current_rates

      ! Input
      integer, intent(in) :: index !<[in] The reference index of the current output

      if (enable_netcdf_support) then
         call write_current_rates_netcdf(index)
      else
         call write_current_rates_txt(index)
      end if

   end subroutine write_current_rates

   subroutine write_H2_CO_col_dens(index)
      use global_variables
      use nautilus_default_io, only: write_H2_CO_col_dens_txt => write_H2_CO_col_dens
      use nautilus_netcdf_io, only: write_H2_CO_col_dens_netcdf => write_H2_CO_col_dens

      ! Input
      integer, intent(in) :: index !<[in] The reference index of the current output

      if (enable_netcdf_support) then
         call write_H2_CO_col_dens_netcdf(index)
      else
         call write_H2_CO_col_dens_txt(index)
      end if

   end subroutine write_H2_CO_col_dens

   subroutine write_abundances(filename)
      use global_variables
      use nautilus_default_io, only: write_abundances_txt => write_abundances

      ! Input
      character(len=*), intent(in) :: filename !<[in] the name of the output file

      if (.not. enable_netcdf_support) then
         call write_abundances_txt(filename)
      end if

   end subroutine write_abundances

end module nautilus_io
