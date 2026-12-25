# Stand-ins for the desktop's keyboard shortcut schemas
configure_file(input: 'fixtures' / 'desktop.gschema.xml', output: 'desktop.gschema.xml', copy: true)

test_schemas = custom_target(
    'test-schemas',
    output: 'gschemas.compiled',
    command: [find_program('glib-compile-schemas'), '--strict', '--targetdir=@OUTDIR@', meson.current_build_dir()],
    build_by_default: true
)

test(
    'overlay',
    test_program,
    args: ['--overlay', overlay.full_path()],
    env: [
        'GSETTINGS_BACKEND=memory',
        'GSETTINGS_SCHEMA_DIR=' + meson.current_build_dir(),
    ],
    depends: [test_schemas, overlay],
    protocol: 'tap',
    timeout: 60
)
