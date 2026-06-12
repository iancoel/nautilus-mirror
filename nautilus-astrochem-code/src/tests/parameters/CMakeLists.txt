add_executable(test-parameters-compounds test_compounds.f90)
target_link_libraries(test-parameters-compounds PRIVATE nautilus::core)
add_test(NAME nautilus-tests:parameters:compounds COMMAND test-parameters-compounds)
