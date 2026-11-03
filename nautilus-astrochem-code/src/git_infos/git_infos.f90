! ******************************************************************************
! MODULE: git_infos
! ******************************************************************************
!
! DESCRIPTION:
! > @brief Automatically generated module (with CMake) that contain
! ! information on code version and branch name.
!
! ******************************************************************************
module git_infos
   implicit none(type, external)

   public

   character(len=40), parameter :: commit = '@GIT_COMMIT@'
   character(len=20), parameter :: branch = '@GIT_BRANCH@'
   character(len=80), parameter :: modifs = '@GIT_MODIFS@'
end module git_infos
