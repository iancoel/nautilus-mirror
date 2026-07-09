# Disable with `-Denable_doxygen=false`
if get_option('enable_doxygen')
    doxygen = find_program('doxygen', required: false)

    if doxygen.found()
        doxyfile_conf = configuration_data()
        doxyfile_conf.set('PROJECT_NAME', meson.project_name())
        doxyfile_conf.set('PROJECT_VERSION', meson.project_version())
        doxyfile_conf.set(
            'PROJECT_DESCRIPTION',
            'Fortran simulation binaries for the NAUTILUS gas-grain chemistry code',
        )
        doxyfile_conf.set('SOURCE_ROOT', meson.project_source_root())

        doxyfile = configure_file(
            input: 'doxygen.conf',
            output: 'Doxyfile',
            configuration: doxyfile_conf,
        )

        run_target('doc', command: [doxygen, doxyfile])
    else
        message('doxygen not found, `doc` target unavailable')
    endif
endif
