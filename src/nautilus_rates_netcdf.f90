program nautilus_rates
   use netcdf, only: nf90_open, nf90_netcdf4, nf90_close, NF90_WRITE, NF90_NOWRITE
   use, intrinsic :: iso_fortran_env
   use numerical_types
   use nautilus_netcdf_io, only: check

   implicit none(type, external)

   character(len=4096) :: filename

   ! Read
   real(double_precision), dimension(:, :, :), allocatable :: abundances !< abundances over time for each species. (nb_species, spatial_resolution,nb_outputs)
   real(double_precision), dimension(:, :), allocatable :: H_number_density !< H_number_density (spatial_resolution,nb_outputs)
   real(double_precision), dimension(:, :, :), allocatable :: reaction_rates !< (spatial_resolution, nb_reactions, nb_outputs)
   integer, dimension(:, :), allocatable :: reactant_compounds_id !< (nb_reactants, nb_reactions)
   integer, dimension(:, :), allocatable :: reactant_compounds_id !< (nb_reactants, nb_reactions)

   ! Computed
   real(double_precision), dimension(:, :, :), allocatable :: densities_species !< densities over time for each species. (nb_species + 1, spatial_resolution,nb_outputs)
   real(double_precision), dimension(:, :, :), allocatable :: reaction_fluxes

   integer :: ncid

   filename = cli_read_netcdf_filename()
   print *, 'Using: `', trim(filename), '`'

   ! Read the values from netcdf file.
   print *, achar(9), '- Reading nautilus outputs.'
   call check(nf90_open(filename, NF90_NOWRITE, ncid))
   call read_reaction_fluxes_inputs(ncid, abundances, H_number_density, reaction_rates, reactant_compounds_id, product_compounds_id)
   call check(nf90_close(ncid))

   ! Compute `densities_species`
   call compute_densities_species(abundances, H_number_density, densities_species)

   ! Compute `reaction_fluxes`
   print *, achar(9), '- Computing `reaction_fluxes`.'
   call compute_reaction_fluxes(reaction_rates, densities_species, reactant_compounds_id, reaction_fluxes)

   ! Write `reaction_fluxes` back to the file.
   call check(nf90_open(filename, NF90_WRITE, ncid))
   call write_reaction_fluxes(ncid, reaction_fluxes)
   call check(nf90_close(ncid))

   print *, shape(reaction_fluxes)
contains
   function cli_read_netcdf_filename() result(filename)
      ! < Get the filename from the command line arguments
      character(len=4096) :: filename
      integer :: n

      n = command_argument_count()
      select case (n)
      case (0)
         filename = 'output.nc'
      case (1)
         call get_command_argument(1, filename)
      case default
         stop 'Too many arguments'
      end select

   end function cli_read_netcdf_filename

   function get_len_dim(ncid, dim_name) result(len)
      use netcdf, only: nf90_inq_dimid, nf90_inquire_dimension

      integer, intent(in) :: ncid
      character(*), intent(in) :: dim_name

      integer :: len
      integer :: dimid

      call check(nf90_inq_dimid(ncid, dim_name, dimid))
      call check(nf90_inquire_dimension(ncid, dimid, len=len))
   end function get_len_dim

   subroutine read_reaction_fluxes_inputs(ncid, abundances, H_number_density, reaction_rates, reactant_compounds_id, product_compounds_id)
      use netcdf, only: nf90_inq_ncid, nf90_inq_varid, nf90_get_var

      integer, intent(in) :: ncid
      real(double_precision), dimension(:, :, :), allocatable, intent(out) :: abundances !< abundances over time for each species. (nb_species, spatial_resolution,nb_outputs)
      real(double_precision), dimension(:, :), allocatable, intent(out) :: H_number_density !< H_number_density (spatial_resolution,nb_outputs)
      real(double_precision), dimension(:, :, :), allocatable, intent(out) :: reaction_rates !< (spatial_resolution, nb_reactions, nb_outputs)

      integer, dimension(:, :), allocatable, intent(out) :: reactant_compounds_id !< (nb_reactants, nb_reactions)
      integer, dimension(:, :), allocatable, intent(out) :: product_compounds_id !< (nb_products, nb_reactions)

      integer :: varid, grpid
      integer :: nb_outputs, nb_spatial, nb_species, nb_reactions, nb_reactants, nb_products

      ! Get network group id
      call check(nf90_inq_ncid(ncid, 'network', grpid))

      ! Get shape from netcdf
      nb_outputs = get_len_dim(ncid, 'time')
      nb_spatial = get_len_dim(ncid, 'spatial')
      nb_species = get_len_dim(ncid, 'species')
      nb_reactions = get_len_dim(ncid, 'reactions')
      nb_reactants = get_len_dim(grpid, 'reactants')
      nb_products = get_len_dim(grpid, 'products')

      ! Allocate outputs
      if (allocated(abundances)) deallocate (abundances)
      allocate (abundances(nb_species, nb_spatial, nb_outputs))

      if (allocated(H_number_density)) deallocate (H_number_density)
      allocate (H_number_density(nb_spatial, nb_outputs))

      if (allocated(reaction_rates)) deallocate (reaction_rates)
      allocate (reaction_rates(nb_spatial, nb_reactions, nb_outputs))

      if (allocated(reactant_compounds_id)) deallocate (reactant_compounds_id)
      allocate (reactant_compounds_id(nb_reactants, nb_reactions))

      if (allocated(product_compounds_id)) deallocate (product_compounds_id)
      allocate (product_compounds_id(nb_products, nb_reactions))

      ! Read outputs
      call check(nf90_inq_varid(ncid, 'abundances', varid))
      call check(nf90_get_var(ncid, varid, abundances))

      call check(nf90_inq_varid(ncid, 'H_number_density', varid))
      call check(nf90_get_var(ncid, varid, H_number_density))

      call check(nf90_inq_varid(ncid, 'rates', varid))
      call check(nf90_get_var(ncid, varid, reaction_rates))

      call check(nf90_inq_varid(grpid, 'reaction_reactants', varid))
      call check(nf90_get_var(grpid, varid, reactant_compounds_id))
   end subroutine read_reaction_fluxes_inputs

   subroutine compute_reaction_fluxes(reaction_rates, densities_species, reactant_compounds_id, reaction_fluxes)
      real(double_precision), dimension(:, :, :), intent(in) :: reaction_rates !< (spatial_resolution, nb_reactions, nb_outputs)
      real(double_precision), dimension(:, :, :), intent(in) :: densities_species !< (nb_species + 1, nb_spatial, nb_outputs)
      integer, dimension(:, :), intent(in) :: reactant_compounds_id !< (nb_reactants, nb_reactions)

      real(double_precision), dimension(:, :, :), allocatable, intent(out) :: reaction_fluxes !< (spatial_resolution, nb_outputs, nb_reactions)

      integer :: nb_spatial, nb_outputs, nb_reactions, nb_reactants
      integer :: i_r, j

      real(double_precision), dimension(:, :), allocatable :: tmp

      nb_spatial = size(densities_species, 2)
      nb_outputs = size(densities_species, 3)

      nb_reactants = size(reactant_compounds_id, 1)
      nb_reactions = size(reactant_compounds_id, 2)

      ! Allocate `densities_species`.
      if (allocated(reaction_fluxes)) deallocate (reaction_fluxes)
      allocate (reaction_fluxes(nb_spatial, nb_outputs, nb_reactions))

      allocate (tmp(nb_spatial, nb_outputs))

      do i_r = 1, nb_reactions
         ! Perform reduction
         tmp = 1.d0
         do j = 1, nb_reactants
            tmp = tmp*densities_species(reactant_compounds_id(j, i_r), :, :)
         end do

         reaction_fluxes(:, :, i_r) = reaction_rates(:, i_r, :)*tmp
      end do

   end subroutine compute_reaction_fluxes

   subroutine compute_densities_species(abundances, H_number_density, densities_species)
      ! transforming abundances to densities.
      ! `no_species` densities is set to `1`.
      real(double_precision), dimension(:, :, :), intent(in) :: abundances !< (nb_species, nb_spatial, nb_outputs)
      real(double_precision), dimension(:, :), intent(in) :: H_number_density !< (nb_spatial, nb_outputs)

      real(double_precision), dimension(:, :, :), allocatable, intent(out) :: densities_species !< (nb_species + 1, nb_spatial, nb_outputs)

      integer :: nb_species, nb_spatial, nb_outputs
      integer :: i_x, i_t

      nb_species = size(abundances, 1)
      nb_spatial = size(abundances, 2)
      nb_outputs = size(abundances, 3)

      ! Allocate `densities_species`.
      if (allocated(densities_species)) deallocate (densities_species)
      allocate (densities_species(nb_species + 1, nb_spatial, nb_outputs))

      ! Compute densities of the species for each spatial points and each output points.
      do concurrent(i_t=1:nb_outputs, i_x=1:nb_spatial)
         densities_species(1:nb_species, i_x, i_t) = abundances(:, i_x, i_t)*H_number_density(i_x, i_t)
      end do

      ! Set densities of `no_species` to `1`.
      densities_species(nb_species + 1, :, :) = 1.d0
   end subroutine compute_densities_species

   subroutine compute_species_rates(reaction_fluxes, reactant_compounds_id, product_compounds_id, species_rates)
      real(double_precision), dimension(:, :, :), intent(in) :: reaction_fluxes !< (spatial_resolution, nb_outputs, nb_reactions)

      integer, dimension(:, :), intent(in) :: reactant_compounds_id !< (nb_reactants, nb_reactions)
      integer, dimension(:, :), intent(in) :: product_compounds_id !< (nb_products, nb_reactions)

      real(double_precision), dimension(:, :, :, :), allocatable, intent(out) :: species_production_rates !< (nb_spatial, nb_outputs,nb_reactions,nb_species)
      real(double_precision), dimension(:, :, :, :), allocatable, intent(out) :: species_destruction_rates !< (nb_spatial, nb_outputs,nb_reactions,nb_species)

      integer :: nb_species, nb_spatial, nb_outputs, nb_reactions
      integer :: i_x, i_t, i_r, i_s

      nb_species = size(abundances, 1)
      nb_spatial = size(abundances, 2)
      nb_outputs = size(abundances, 3)

      nb_reactions = size(reactant_compounds_id, 2)

      if (allocated(species_production_rates)) deallocate (species_production_rates)
      allocate (species_production_rates(nb_spatial, nb_outputs, nb_reactions, nb_species))

      if (allocated(species_destruction_rates)) deallocate (species_destruction_rates)
      allocate (species_destruction_rates(nb_spatial, nb_outputs, nb_reactions, nb_species))

      species_production_rates = 0.d0
      species_destruction_rates = 0.d0

      do concurrent(i_s=1:nb_species, i_r=1:nb_reactions)
         ! By default 0
         ! Set to reaction_fluxes if the species appear on the proper side
         ! BUG: do not take into account that species can appear multiple times, seems to be old behavior.

         if (any(reactant_compounds_id(:, i_r) == i_s)) species_destruction_rates(:, :, i_r, i_s) = reaction_fluxes(:, :, i_r)

         if (any(product_compounds_id(:, i_r) == i_s)) species_production_rates(:, :, i_r, i_s) = reaction_fluxes(:, :, i_r)
      end do

   end subroutine compute_species_rates

   subroutine write_reaction_fluxes(ncid, reaction_fluxes)
      !< This subroutine find or create the variable in the netcdf file, then write the `reaction_fluxes` to it.
      use netcdf, only: nf90_inq_dimid, nf90_noerr, nf90_inq_varid, nf90_enddef, nf90_redef, nf90_put_var
      use nautilus_netcdf_io, only: define_real_var, check
      integer, intent(in) :: ncid
      real(double_precision), dimension(:, :, :), intent(in) :: reaction_fluxes

      character(*), parameter :: var_name = 'reaction_fluxes'

      integer :: varid_reaction_fluxes, status

      ! Find variable or create it.
      status = nf90_inq_varid(ncid, var_name, varid_reaction_fluxes)
      if (status /= nf90_noerr) then
         print *, achar(9), '- Creating  new dataset: `', var_name, '`'
         block
            integer :: dim_spatial, dim_outputs, dim_reactions

            ! Enter define mode
            call check(nf90_redef(ncid))

            ! Fetch dim of the variable
            call check(nf90_inq_dimid(ncid, 'spatial', dim_spatial))
            call check(nf90_inq_dimid(ncid, 'time', dim_outputs))
            call check(nf90_inq_dimid(ncid, 'reactions', dim_reactions))

            ! Define new variable
            call define_real_var(ncid, var_name, [dim_spatial, dim_outputs, dim_reactions], varid_reaction_fluxes)

            ! Exit define mode
            call check(nf90_enddef(ncid))
         end block
      end if

      block
         integer :: dim_spatial, dim_outputs, dim_reactions, dim_species
      end block

      ! Write variable
      print *, achar(9), '- Writing `reaction_fluxes`.'
      call check(nf90_put_var(ncid, varid, reaction_fluxes))
   end subroutine write_reaction_fluxes

end program nautilus_rates
