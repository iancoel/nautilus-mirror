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

   character(len=40), parameter :: commit = '${GIT_COMMIT_ID}'  ! < commit ID when binary was compiled
   character(len=20), parameter :: branch = '${GIT_BRANCH}'  ! < branch name when compilation occurred
   character(len=80), parameter :: modifs = '${GIT_COMMIT_DIFFS}'
end module git_infos
