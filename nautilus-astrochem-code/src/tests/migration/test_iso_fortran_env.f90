program test_io_netcdf
   use, intrinsic :: iso_fortran_env
   implicit none(type, external)

   if (Character_Storage_Size /= 8) then
      error stop
   end if

   if (Error_Unit /= 0) then
      error stop
   end if

   if (File_Storage_Size /= 8) then
      error stop
   end if

   if (Input_Unit /= 5) then
      error stop
   end if

   if (IOSTAT_END /= -1) then
      error stop
   end if

   if (IOSTAT_EOR /= -2) then
      error stop
   end if

   if (Numeric_Storage_Size /= 32) then
      error stop
   end if

   if (Output_Unit /= 6) then
      error stop

   end if
end program test_io_netcdf
