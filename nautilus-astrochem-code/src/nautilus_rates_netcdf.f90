module nautilus_rates_inputs
   use numerical_types, only: double_precision
   implicit none(type, external)
   private
   type network_shape_t
      integer :: nb_reactions
      integer :: nb_species

      integer :: nb_reactants = 3
      integer :: nb_products = 5
   end type network_shape_t

   type network_t
      type(network_shape_t) :: shape

      integer, dimension(:, :), allocatable :: reactant_compounds_id !< (nb_reactants, nb_reactions)
      integer, dimension(:, :), allocatable :: product_compounds_id !< (nb_products, nb_reactions)
   end type network_t

   type inputs_t
      !< Values read from the nautilus simulation

      integer :: nb_outputs
      integer :: nb_spatial

      type(network_t) :: network !< idx of the species of each reactions

      real(double_precision), dimension(:, :, :), allocatable :: abundances !< abundances over time for each species. (nb_species, nb_spatial,nb_outputs)
      real(double_precision), dimension(:, :), allocatable :: H_number_density !< H_number_density (nb_spatial,nb_outputs)
      real(double_precision), dimension(:, :, :), allocatable :: rate_coeffs !< ( nb_reactions,nb_spatial, nb_outputs)

   contains
      procedure :: read_inputs
   end type inputs_t

   public :: network_t, inputs_t
contains
   subroutine read_inputs(self, ncid)
      use nautilus_netcdf_io, only: check
      use netcdf, only: nf90_inq_ncid, nf90_inq_varid, nf90_get_var

      class(inputs_t), intent(inout) :: self
      integer, intent(in) :: ncid

      integer :: varid, grp_network_id, grp_physical_parameters_id
      integer :: nb_outputs, nb_spatial, nb_species, nb_reactions, nb_reactants, nb_products

      ! Get subgroup ids
      call check(nf90_inq_ncid(ncid, 'network', grp_network_id))
      call check(nf90_inq_ncid(ncid, 'physical-parameters', grp_physical_parameters_id))

      ! Get shape from netcdf (reactants/products dims live in the `network` group)
      nb_outputs = get_len_dim(ncid, 'time')
      nb_spatial = get_len_dim(ncid, 'spatial')

      nb_species = get_len_dim(ncid, 'species')
      nb_reactions = get_len_dim(ncid, 'reactions')
      nb_reactants = get_len_dim(grp_network_id, 'reactants')
      nb_products = get_len_dim(grp_network_id, 'products')

      ! Allocate outputs
      self%nb_outputs = nb_outputs
      self%nb_spatial = nb_spatial
      allocate (self%abundances(nb_species, nb_spatial, nb_outputs))
      allocate (self%H_number_density(nb_spatial, nb_outputs))
      allocate (self%rate_coeffs(nb_reactions, nb_spatial, nb_outputs))

      self%network%shape%nb_species = nb_species
      self%network%shape%nb_reactions = nb_reactions
      self%network%shape%nb_reactants = nb_reactants
      self%network%shape%nb_products = nb_products
      allocate (self%network%reactant_compounds_id(nb_reactants, nb_reactions))
      allocate (self%network%product_compounds_id(nb_products, nb_reactions))

      ! Read outputs
      call check(nf90_inq_varid(ncid, 'abundances', varid))
      call check(nf90_get_var(ncid, varid, self%abundances))

      call check(nf90_inq_varid(grp_physical_parameters_id, 'H_number_density', varid))
      call check(nf90_get_var(grp_physical_parameters_id, varid, self%H_number_density))

      call check(nf90_inq_varid(ncid, 'rate_coeffs', varid))
      call check(nf90_get_var(ncid, varid, self%rate_coeffs))

      call check(nf90_inq_varid(grp_network_id, 'reaction_reactants', varid))
      call check(nf90_get_var(grp_network_id, varid, self%network%reactant_compounds_id))

      call check(nf90_inq_varid(grp_network_id, 'reaction_products', varid))
      call check(nf90_get_var(grp_network_id, varid, self%network%product_compounds_id))
   end subroutine read_inputs

   function get_len_dim(ncid, dim_name) result(length)
      use nautilus_netcdf_io, only: check
      use netcdf, only: nf90_inq_dimid, nf90_inquire_dimension

      integer, intent(in) :: ncid
      character(*), intent(in) :: dim_name

      integer :: length
      integer :: dimid

      call check(nf90_inq_dimid(ncid, dim_name, dimid))
      call check(nf90_inquire_dimension(ncid, dimid, len=length))
   end function get_len_dim
end module nautilus_rates_inputs

module nautilus_rates_computations
   use nautilus_rates_inputs, only: network_t
   use numerical_types, only: double_precision
   implicit none(type, external)
   private
   type species_rate_t
      !< This type allows to describe the rates of a species in function of a reaction.
      ! Only the non null components are stored.

      ! This can be seen as a CSR (compressed sparse row) format for the
      ! species x reactions matrix (row = species, column = reaction), where each
      ! stored non-zero entry is itself a (nb_spatial, nb_outputs) array of rates.

      integer :: n_non_zeros !< Must be equal to `cumsum_reactions_per_species(nb_species+1)`
      integer, dimension(:), allocatable :: cumsum_reactions_per_species !< (nb_species + 1,) Cumulative sum of the number of reaction where species present
      integer, dimension(:), allocatable :: reactions_per_species !< (n_non_zeros,) Contiguous array of bucket of size `cumsum_reactions_per_species(i) - cumsum_reactions_per_species(i+1)`
      ! In each bucket the reaction index where the species is present.
      ! This allows to index linearly the only the non zero part of the product between species and reactions.

      real(double_precision), dimension(:, :, :), allocatable :: rates !< ( nb_spatial, nb_outputs, n_non_zeros) rates of change of a species in function of a reaction.

   contains
      procedure :: fill_rates
   end type species_rate_t

   type species_rates_t
      !< Store the rates of destruction/production per species for each non-zeros reactions
      integer :: nb_spatial
      integer :: nb_outputs
      integer :: nb_species

      type(species_rate_t) :: destruction
      type(species_rate_t) :: production

   contains
      procedure :: from_network
   end type species_rates_t

   public :: species_rates_t
contains
   pure function cumsum(v)
      integer, dimension(:), intent(in) :: v

      integer :: i
      integer, dimension(size(v) + 1) :: cumsum

      cumsum = [(sum(v(1:i)), i=0, size(v))]
   end function cumsum

   subroutine from_network(self, network, nb_spatial, nb_outputs)
      class(species_rates_t), intent(inout) :: self

      type(network_t), intent(in) :: network
      integer, intent(in) :: nb_spatial
      integer, intent(in) :: nb_outputs

      ! Get shapes
      self%nb_spatial = nb_spatial
      self%nb_outputs = nb_outputs
      self%nb_species = network%shape%nb_species

      call compute_species_bucket_sizes(network, self)

      ! Allocate rest of the arrays
      allocate (self%destruction%reactions_per_species(self%destruction%n_non_zeros))
      allocate (self%production%reactions_per_species(self%production%n_non_zeros))

      allocate (self%destruction%rates(nb_spatial, nb_outputs, self%destruction%n_non_zeros))
      allocate (self%production%rates(nb_spatial, nb_outputs, self%production%n_non_zeros))

      ! Fill buckets
      call fill_species_buckets(network, self)
   end subroutine from_network

   subroutine compute_species_bucket_sizes(network, output)
      type(network_t), intent(in) :: network

      type(species_rates_t), intent(inout) :: output

      integer, dimension(:), allocatable :: nb_reaction_per_species_reactant, nb_reaction_per_species_product !< (nb_species, )
      integer, dimension(:), allocatable :: last_reaction_reactant, last_reaction_product !< (nb_species, )

      integer :: i_r, i_s, j
      integer :: nb_species, nb_reactants, nb_products, idx_fake_species

      nb_reactants = network%shape%nb_reactants
      nb_products = network%shape%nb_products
      nb_species = network%shape%nb_species
      idx_fake_species = nb_species + 1

      ! First step, for each species, identify the number of reactions.
      ! Allocate counters
      allocate (nb_reaction_per_species_reactant(nb_species))
      allocate (nb_reaction_per_species_product(nb_species))
      nb_reaction_per_species_reactant = 0
      nb_reaction_per_species_product = 0

      ! Allocate deduplication per side
      allocate (last_reaction_reactant(nb_species))
      allocate (last_reaction_product(nb_species))
      last_reaction_reactant = 0
      last_reaction_product = 0

      ! Count reactions per species
      do i_r = 1, network%shape%nb_reactions
         do j = 1, nb_reactants
            i_s = network%reactant_compounds_id(j, i_r)

            if (i_s == idx_fake_species) cycle
            if (last_reaction_reactant(i_s) == i_r) cycle

            nb_reaction_per_species_reactant(i_s) = nb_reaction_per_species_reactant(i_s) + 1
            last_reaction_reactant(i_s) = i_r
         end do

         do j = 1, nb_products
            i_s = network%product_compounds_id(j, i_r)

            if (i_s == idx_fake_species) cycle
            if (last_reaction_product(i_s) == i_r) cycle

            nb_reaction_per_species_product(i_s) = nb_reaction_per_species_product(i_s) + 1
            last_reaction_product(i_s) = i_r
         end do
      end do

      ! Compute and store cumsum
      output%destruction%cumsum_reactions_per_species = cumsum(nb_reaction_per_species_reactant)
      output%production%cumsum_reactions_per_species = cumsum(nb_reaction_per_species_product)

      ! Set number total number of non zeros reactions
      output%destruction%n_non_zeros = output%destruction%cumsum_reactions_per_species(idx_fake_species)
      output%production%n_non_zeros = output%production%cumsum_reactions_per_species(idx_fake_species)
   end subroutine compute_species_bucket_sizes

   subroutine fill_species_buckets(network, output)
      type(network_t), intent(in) :: network
      type(species_rates_t), intent(inout) :: output

      integer, dimension(:), allocatable :: species_reactant_idx, species_product_idx !< (nb_species + 1, ), cumulative size of each species bucket
      integer, dimension(:), allocatable :: last_reaction_reactant, last_reaction_product !< (nb_species, )
      integer :: i_r, i_s, j, i_b

      integer :: nb_reactants, nb_products
      integer :: nb_species, idx_fake_species

      nb_reactants = network%shape%nb_reactants
      nb_products = network%shape%nb_products
      nb_species = network%shape%nb_species
      idx_fake_species = nb_species + 1

      ! Make a copy of the arrays
      species_reactant_idx = output%destruction%cumsum_reactions_per_species
      species_product_idx = output%production%cumsum_reactions_per_species

      ! Allocate deduplication per side
      allocate (last_reaction_reactant(nb_species))
      allocate (last_reaction_product(nb_species))
      last_reaction_reactant = 0
      last_reaction_product = 0

      ! Fill buckets per species
      ! species_reactant_idx(i_s) + 1 get the start of the bucket of the i_s-species.
      ! By incrementing it, we take into account how we fill them.
      do i_r = 1, network%shape%nb_reactions

         do j = 1, nb_reactants
            i_s = network%reactant_compounds_id(j, i_r)

            if (i_s == idx_fake_species) cycle
            if (last_reaction_reactant(i_s) == i_r) cycle

            ! Get index for the species
            i_b = species_reactant_idx(i_s) + 1
            output%destruction%reactions_per_species(i_b) = i_r
            ! Store back new index
            species_reactant_idx(i_s) = i_b

            last_reaction_reactant(i_s) = i_r
         end do

         do j = 1, nb_products
            i_s = network%product_compounds_id(j, i_r)

            if (i_s == idx_fake_species) cycle
            if (last_reaction_product(i_s) == i_r) cycle

            ! Get index for the species
            i_b = species_product_idx(i_s) + 1
            output%production%reactions_per_species(i_b) = i_r
            ! Store back new index
            species_product_idx(i_s) = i_b

            last_reaction_product(i_s) = i_r
         end do
      end do
   end subroutine fill_species_buckets

   subroutine fill_rates(self, reaction_fluxes)
      class(species_rate_t), intent(inout) :: self
      real(double_precision), dimension(:, :, :), allocatable, intent(in) :: reaction_fluxes !< ( nb_spatial, nb_outputs, nb_reactions)

      integer :: i

      ! Fill the rates for every entry
      do concurrent(i=1:self%n_non_zeros)
         self%rates(:, :, i) = reaction_fluxes(:, :, self%reactions_per_species(i))
      end do

   end subroutine fill_rates

end module nautilus_rates_computations

program nautilus_rates
   use, intrinsic :: iso_fortran_env

   use netcdf, only: nf90_open, nf90_close, NF90_NOWRITE, NF90_WRITE

   use nautilus_netcdf_io, only: check
   use nautilus_rates_computations, only: species_rates_t
   use nautilus_rates_inputs, only: inputs_t, network_t
   use numerical_types, only: double_precision

   implicit none(type, external)

   character(len=4096) :: filename
   integer :: ncid

   type(inputs_t) :: inputs
   type(species_rates_t) :: species_rates

   ! Computed
   real(double_precision), dimension(:, :, :), allocatable :: densities_species !< densities over time for each species. (nb_species + 1, nb_spatial,nb_outputs)
   real(double_precision), dimension(:, :, :), allocatable :: reaction_fluxes !< ( nb_spatial, nb_outputs, nb_reactions)

   filename = cli_read_netcdf_filename()
   print *, 'Using: `', trim(filename), '`'

   ! Read the values from netcdf file.
   print *, achar(9), '- Reading nautilus outputs.'
   call check(nf90_open(filename, NF90_NOWRITE, ncid))
   call inputs%read_inputs(ncid)
   call check(nf90_close(ncid))

   ! Initialize sparse matrix for the species rates
   call species_rates%from_network(inputs%network, inputs%nb_spatial, inputs%nb_outputs)

   print *, achar(9), '- Computing `densities_species`.'
   call compute_densities_species(inputs, densities_species)

   print *, achar(9), '- Computing `reaction_fluxes` (rates).'
   call compute_reaction_fluxes(inputs, densities_species, reaction_fluxes)

   ! Compute species rates
   print *, achar(9), '- Computing destruction/production species rates.'
   call species_rates%destruction%fill_rates(reaction_fluxes)
   call species_rates%production%fill_rates(reaction_fluxes)

   ! Write `reaction_fluxes` and the species rates back to the file.
   print *, achar(9), '- Writing `rates` group.'
   call check(nf90_open(filename, NF90_WRITE, ncid))
   call write_outputs(ncid, reaction_fluxes, species_rates)
   call check(nf90_close(ncid))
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

   subroutine compute_reaction_fluxes(inputs, densities_species, reaction_fluxes)
      type(inputs_t), intent(in) :: inputs
      real(double_precision), dimension(:, :, :), intent(in) :: densities_species !< (nb_species + 1, nb_spatial, nb_outputs)

      real(double_precision), dimension(:, :, :), allocatable, intent(out) :: reaction_fluxes !< (nb_spatial, nb_outputs, nb_reactions)

      integer :: nb_spatial, nb_outputs, nb_reactions, nb_reactants
      integer :: i_r
      real(double_precision), dimension(:, :), allocatable :: tmp

      nb_spatial = inputs%nb_spatial
      nb_outputs = inputs%nb_outputs
      nb_reactants = inputs%network%shape%nb_reactants
      nb_reactions = inputs%network%shape%nb_reactions

      ! Allocate `densities_species`.
      if (allocated(reaction_fluxes)) deallocate (reaction_fluxes)
      allocate (reaction_fluxes(nb_spatial, nb_outputs, nb_reactions))

      allocate (tmp(nb_spatial, nb_outputs))

      do concurrent(i_r=1:nb_reactions)
         ! Perform reduction
         tmp = product(densities_species(inputs%network%reactant_compounds_id(:, i_r), :, :), dim=1)
         reaction_fluxes(:, :, i_r) = inputs%rate_coeffs(i_r, :, :)*tmp
      end do
   end subroutine compute_reaction_fluxes

   subroutine compute_densities_species(inputs, densities_species)
      ! transforming abundances to densities.
      ! `idx_fake_species` densities is set to `1`.
      type(inputs_t), intent(in) :: inputs

      real(double_precision), dimension(:, :, :), allocatable, intent(out) :: densities_species !< (nb_species + 1, nb_spatial, nb_outputs)

      integer :: nb_species, nb_spatial, nb_outputs, idx_fake_species
      integer :: i_x, i_t

      nb_species = inputs%network%shape%nb_species
      nb_spatial = inputs%nb_spatial
      nb_outputs = inputs%nb_outputs
      idx_fake_species = nb_species + 1

      ! Allocate `densities_species`.
      if (allocated(densities_species)) deallocate (densities_species)
      allocate (densities_species(nb_species + 1, nb_spatial, nb_outputs))

      ! Compute densities of the species for each spatial points and each output points.
      do concurrent(i_t=1:nb_outputs, i_x=1:nb_spatial)
         densities_species(1:nb_species, i_x, i_t) = inputs%abundances(:, i_x, i_t)*inputs%H_number_density(i_x, i_t)
      end do

      ! Set densities of the fake species to `1`.
      densities_species(idx_fake_species, :, :) = 1.0d0
   end subroutine compute_densities_species

   subroutine write_outputs(ncid, reaction_fluxes, species_rates)
      use nautilus_netcdf_io, only: define_real_var, check
      !< Create (or reuse) the `fluxes` group and write `reaction_fluxes` plus the
      !< full CSR representation of the species destruction/production rates.
      use netcdf, only: nf90_inq_ncid, nf90_def_grp, nf90_def_dim, nf90_def_var, nf90_inq_dimid, &
                        nf90_put_att, nf90_inq_varid, nf90_enddef, nf90_redef, nf90_put_var, nf90_noerr, NF90_INT

      integer, intent(in) :: ncid

      real(double_precision), dimension(:, :, :), intent(in) :: reaction_fluxes !< reaction_rates
      type(species_rates_t), intent(in) :: species_rates

      integer :: grp_fluxes_id
      integer :: dim_spatial, dim_time, dim_reactions, dim_destruction, dim_production, dim_indptr
      integer :: vid_reaction_rates
      integer :: vid_d_rates, vid_d_idx, vid_d_indptr
      integer :: vid_p_rates, vid_p_idx, vid_p_indptr
      integer :: istatus

      istatus = nf90_inq_ncid(ncid, 'rates', grp_fluxes_id)

      if (istatus == nf90_noerr) then
         ! Group already there: look up the existing variables to overwrite them.
         call check(nf90_inq_varid(grp_fluxes_id, 'reaction_rates', vid_reaction_rates))

         call check(nf90_inq_varid(grp_fluxes_id, 'destruction_rates', vid_d_rates))
         call check(nf90_inq_varid(grp_fluxes_id, 'destruction_reactions_per_species', vid_d_idx))
         call check(nf90_inq_varid(grp_fluxes_id, 'destruction_cumsum_reactions_per_species', vid_d_indptr))

         call check(nf90_inq_varid(grp_fluxes_id, 'production_rates', vid_p_rates))
         call check(nf90_inq_varid(grp_fluxes_id, 'production_reactions_per_species', vid_p_idx))
         call check(nf90_inq_varid(grp_fluxes_id, 'production_cumsum_reactions_per_species', vid_p_indptr))
      else
         ! Create the group, its dimensions and variables.
         call check(nf90_redef(ncid))
         call check(nf90_def_grp(ncid, 'rates', grp_fluxes_id))

         ! `spatial`, `time` and `reactions` are root dims inherited by the subgroup.
         call check(nf90_inq_dimid(ncid, 'spatial', dim_spatial))
         call check(nf90_inq_dimid(ncid, 'time', dim_time))
         call check(nf90_inq_dimid(ncid, 'reactions', dim_reactions))

         ! Sparse reaction axes (one per side) and the shared indptr axis (nb_species + 1).
         call check(nf90_def_dim(grp_fluxes_id, 'destruction_reactions', species_rates%destruction%n_non_zeros, dim_destruction))
         call check(nf90_def_dim(grp_fluxes_id, 'production_reactions', species_rates%production%n_non_zeros, dim_production))
         call check(nf90_def_dim(grp_fluxes_id, 'species_indptr', species_rates%nb_species + 1, dim_indptr))

         call define_real_var(grp_fluxes_id, 'reaction_rates', [dim_spatial, dim_time, dim_reactions], vid_reaction_rates)
         call check(nf90_put_att(grp_fluxes_id, vid_reaction_rates, name='units', values='cm^-3 s^-1'))

         ! Destruction CSR.
         call check(nf90_def_var(grp_fluxes_id, 'destruction_cumsum_reactions_per_species', NF90_INT, [dim_indptr], vid_d_indptr))
         call check(nf90_def_var(grp_fluxes_id, 'destruction_reactions_per_species', NF90_INT, [dim_destruction], vid_d_idx))
         call define_real_var(grp_fluxes_id, 'destruction_rates', [dim_spatial, dim_time, dim_destruction], vid_d_rates, &
                              units='cm^-3 s^-1')

         ! Production CSR.
         call check(nf90_def_var(grp_fluxes_id, 'production_cumsum_reactions_per_species', NF90_INT, [dim_indptr], vid_p_indptr))
         call check(nf90_def_var(grp_fluxes_id, 'production_reactions_per_species', NF90_INT, [dim_production], vid_p_idx))
         call define_real_var(grp_fluxes_id, 'production_rates', [dim_spatial, dim_time, dim_production], vid_p_rates, &
                              units='cm^-3 s^-1')

         call check(nf90_enddef(ncid))
      end if

      ! Write the values.
      call check(nf90_put_var(grp_fluxes_id, vid_reaction_rates, reaction_fluxes))

      call check(nf90_put_var(grp_fluxes_id, vid_d_rates, species_rates%destruction%rates))
      call check(nf90_put_var(grp_fluxes_id, vid_d_idx, species_rates%destruction%reactions_per_species))
      call check(nf90_put_var(grp_fluxes_id, vid_d_indptr, species_rates%destruction%cumsum_reactions_per_species))

      call check(nf90_put_var(grp_fluxes_id, vid_p_rates, species_rates%production%rates))
      call check(nf90_put_var(grp_fluxes_id, vid_p_idx, species_rates%production%reactions_per_species))
      call check(nf90_put_var(grp_fluxes_id, vid_p_indptr, species_rates%production%cumsum_reactions_per_species))
   end subroutine write_outputs

end program nautilus_rates
