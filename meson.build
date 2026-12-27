project(
    'com.oculusdesktop.shortcut-overlay',
    'vala', 'c',
    version: '27.0'
)

gnome = import('gnome')
i18n = import('i18n')

add_global_arguments(
    '-DGETTEXT_PACKAGE="@0@"'.format(meson.project_name()),
    language:'c'
)

config_data = configuration_data()
config_data.set_quoted('LOCALEDIR', join_paths(get_option('prefix'), get_option('localedir')))
config_data.set_quoted('GETTEXT_PACKAGE', meson.project_name())
config_file = configure_file(
    input: 'src/Config.vala.in',
    output: '@BASENAME@',
    configuration: config_data
)

subdir('data')
subdir('po')

overlay_sources = files(
    'src/MainWindow.vala',
    'src/ShortcutLabel.vala',
    'src/Views/ShortcutsView.vala'
)

overlay_deps = [
    dependency('glib-2.0'),
    dependency('gobject-2.0'),
    dependency('granite-9', version: '>= 9.0.0'),
    dependency('gtk4'),
    dependency('marble-9'),
    # marble-9.vapi refers to Adw and ships no .deps file saying so
    dependency('libadwaita-1'),
    dependency('gee-0.8'),
    dependency('pantheon-wayland-1'),
    meson.get_compiler('vala').find_library('posix')
]

overlay = executable(
    meson.project_name(),
    'src/Application.vala',
    overlay_sources,
    gresource,
    config_file,
    dependencies: overlay_deps,
    install : true
)

# The overlay's own sources, built into a program that looks at what they show
test_program = executable(
    'test-overlay',
    overlay_sources, config_file, files('tests' / 'overlay-test.vala'),
    dependencies: overlay_deps,
    build_by_default: false
)

subdir('tests')
