add_executable(test-migration-iso_fortran_env test_iso_fortran_env.f90)
add_test(NAME nautilus-tests:migration:iso_fortran_env COMMAND test-migration-iso_fortran_env)
