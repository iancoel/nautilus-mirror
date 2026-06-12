add_executable(test-io-netcdf test_io_netcdf.f90)
target_link_libraries(test-io-netcdf PRIVATE nautilus-impl-io)
add_test(NAME nautilus-tests:io:netcdf COMMAND test-io-netcdf)
