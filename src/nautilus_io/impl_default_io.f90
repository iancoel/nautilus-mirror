!******************************************************************************
! MODULE: nautilus_default_io
!******************************************************************************
!
! DESCRIPTION:
!> @brief Implement write calls to txt/raw files.
!
!******************************************************************************


module nautilus_default_io
   implicit none
   private
   public write_species, write_elemental_abundances, write_current_output, write_current_rates, write_H2_CO_col_dens,&
    write_abundances
contains
   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   !> @author
   !> Franck Hersant
   !
   !> @date 2000
   !
   ! DESCRIPTION:
   !> @brief Write the list of species and the corresponding index in an
   !! output file 'species.out'.
   !
   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   subroutine write_species()
      use global_variables

      implicit none

      ! Locals
      integer :: i

      open (10, file = 'species.out')
      ! Write 'ggo_spec.d': 5 columns of numbered species=====================
      write (10, '(5(I4,")",1X,A11,1X))') (I, species_name(I), I = 1, nb_species)
      close (10)

      return
   end subroutine write_species


   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   !> @author
   !> Christophe Cossou
   !
   !> @date 2014
   !
   ! DESCRIPTION:
   !> @brief Write the list of elemental species with their abundances and mass.
   !
   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   subroutine write_elemental_abundances(filename, el_abundances)

      use global_variables

      implicit none

      ! Input
      character(len = *), intent(in) :: filename !< [in] the name of the output file
      real(double_precision), intent(in), dimension(NB_PRIME_ELEMENTS) :: el_abundances !< [in] Elemental abundances, either initial or current ones

      ! Locals
      integer :: i

      open (10, file = filename)
      write (10, '(a)') '! Species name ; abundance (relative to H) ; mass (AMU)'
      do i = 1, NB_PRIME_ELEMENTS

         write (10, '(a,es10.4e2, f8.3)') species_name(PRIME_ELEMENT_IDX(i)), el_abundances(i), elemental_mass(i)

      end do
      close (10)

      return
   end subroutine write_elemental_abundances


   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   !> @author
   !> Franck Hersant & Christophe Cossou
   !
   !> @date 2000
   !
   ! DESCRIPTION:
   !> @brief Write all abundances for all species in an output file at each
   !! output time. The total number of output files related to abundances
   !! will be equal to the number of timestep, not equally spaced in time.\n\n
   !! Output filename is of the form : abundances.000001.out
   !
   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   subroutine write_current_output(index)
      ! Writes 1D outputs
      use global_variables

      implicit none

      ! Input
      integer, intent(in) :: index !<[in] The reference index of the current output

      ! Locals
      character(len = 80) :: filename_output

      write (filename_output, '(a,i0.6,a)') 'abundances.', index, '.out'

      open (UNIT = 35, file = filename_output, form = 'unformatted')

      write (35) current_time
      write (35) gas_temperature(1:spatial_resolution), dust_temperature(1:spatial_resolution), &
         & H_number_density(1:spatial_resolution), visual_extinction(1:spatial_resolution), &
         & CR_IONISATION_RATE_1D(1:spatial_resolution)
      write (35) abundances(1:nb_species, 1:spatial_resolution)
      close (35)

      return
   end subroutine write_current_output

   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   !> @author
   !> Franck Hersant
   !
   !> @date 2000
   !
   ! DESCRIPTION:
   !> @brief Write rates of all chemical reactions for the current timestep.
   !! The total number of files will be equal to the total number of timesteps, the
   !! routine being called at the end of each timestep.\n\n
   !! Output filename is of the form : rates.000001.out
   !
   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   subroutine write_current_rates(index)

      use global_variables

      implicit none

      ! Input
      integer, intent(in) :: index !<[in] The reference index of the current output

      ! Locals
      character(len = 80) :: filename_output

      write (filename_output, '(a,i0.6,a)') 'rates.', index, '.out'

      open (45, file = filename_output, form = 'unformatted')

      write (45) reaction_rates_1D

      close (45)

      return
   end subroutine write_current_rates

   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   !> @author
   !> Valentine Wakelam
   !
   !> @date 2014
   !
   ! DESCRIPTION:
   !> @brief Write the H2 and CO column density computed by the model - used
   !   for the self-shielding of H2 and CO from the UV photons
   !
   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   subroutine write_H2_CO_col_dens(index)

      use global_variables

      implicit none

      ! Input
      integer, intent(in) :: index !<[in] The reference index of the current output

      ! Locals
      character(len = 80) :: filename_output
      integer :: i

      write (filename_output, '(a,i0.6,a)') 'col_dens.', index, '.out'

      open (55, file = filename_output)

      ! Header
      write (55, '(50a)') 'H column density (cm-2) H2 column density (cm-2)  CO column density (cm-2)  N2 column density (cm-2)'

      do i = 1, spatial_resolution
         write (55, *) NH_z(i), NH2_z(i), NCO_z(i), NN2_z(i)
      end do

      close (55)

      return
   end subroutine write_H2_CO_col_dens

   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   !> @author
   !> Franck Hersant
   !
   !> @date 2000
   !
   ! DESCRIPTION:
   !> @brief Write the total chemical composition of the actual timestep in
   !! a file whose name is given as an input parameter. This allow to use the
   !! same routine to write input, temporary and output files
   !
   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   subroutine write_abundances(filename)

      use global_variables

      implicit none

      ! Input
      character(len = *), intent(in) :: filename !<[in] the name of the output file

      ! Locals
      integer :: i
      character(len = 80) :: line_format

      open (13, file = filename)

      ! Header
      write (13, '(5(a,es10.3e2),a)') '!time =', current_time, ' s ; density = ', H_number_density, &
         ' part/cm^3 ; temperature=', gas_temperature, ' K ; visual extinction = ', visual_extinction, &
         ' [mag] ; CR ionisation rate = ', CR_IONISATION_RATE_1D, ' s-1'

      ! To adapt the format in function of the 1D number of points
      write (line_format, '(a,i0,a)') '(a," = ",', spatial_resolution, '(es12.5e2))'

      do i = 1, nb_species
         write (13, line_format) trim(species_name(i)), abundances(i, 1:spatial_resolution)
      end do

      close (13)

      return
   end subroutine write_abundances

end module nautilus_default_io