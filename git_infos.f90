!******************************************************************************
! MODULE: git_infos
!******************************************************************************
!
! DESCRIPTION: 
!> @brief Automatically generated module (with Makefile.py) that contain
!! information on code version and branch name. 
!
!> @warning Do not modify this file manually !
!
!******************************************************************************
module git_infos
implicit none

character(len=40), parameter :: commit = 'f9fc40c52987ecfbff4e07fd9ed2d9cce4bcae44' !< commit ID when binary was compiled 
character(len=6), parameter :: branch = 'master' !< branch name when compilation occured
character(len=80), parameter :: modifs = '/!\ There is non committed modifications'

end module git_infos