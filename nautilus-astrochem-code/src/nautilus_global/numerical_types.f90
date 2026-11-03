!******************************************************************************
! MODULE: numerical_types
!******************************************************************************
!
! DESCRIPTION:
!> @brief Module that define simple and double precision parameters.
!!\n\n
!!\n real(sp) :: a ! real simple precision
!!\n real(dp) :: b ! real double precision
!
!******************************************************************************

module numerical_types
   use, intrinsic :: iso_fortran_env, only: simple_precision => real32, double_precision => real64
   implicit none(type, external)
   ! To be used as `real(simple_precision) :: arg` or `real(double_precision) :: arg`.

   public
end module numerical_types
