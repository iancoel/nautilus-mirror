program test_io_netcdf
   use nautilus_netcdf_io, only: nautilus_output_shape, init_netcdf
   use global_variables
   implicit none (type, external)

   type(nautilus_output_shape) :: output_shape
   logical :: file_exists

   ! Globals needed to be set
   netcdf_filename = "test_io_netcdf.h5"
   call initialize_global_arrays()
   NB_PRIME_ELEMENTS = 13
   allocate (element_name(NB_PRIME_ELEMENTS))
   allocate (elemental_mass(NB_PRIME_ELEMENTS))

   call init_netcdf(filename=netcdf_filename, shapes=output_shape)

   inquire (FILE=netcdf_filename, EXIST=file_exists)

   if (.not. file_exists) then
      error stop  ! File does not exist.
   end if

end program test_io_netcdf
