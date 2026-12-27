// Checks what the shortcut overlay shows for the shortcuts that are set, and that running it again closes it

private string overlay_path;

private void settle (uint ms = 100) {
    var loop = new MainLoop ();
    Timeout.add (ms, () => {
        loop.quit ();
        return Source.REMOVE;
    });
    loop.run ();
}

private void collect (Gtk.Widget widget, Type type, GenericArray<Gtk.Widget> into) {
    if (widget.get_type ().is_a (type)) {
        into.add (widget);
    }
    for (var child = widget.get_first_child (); child != null; child = child.get_next_sibling ()) {
        collect (child, type, into);
    }
}

private GenericArray<Gtk.Widget> all (Gtk.Widget root, Type type) {
    var found = new GenericArray<Gtk.Widget> ();
    collect (root, type, found);
    return found;
}

// A row's keys, joined with "+"
private string keys_of (ShortcutLabel row) {
    var box = row.get_last_child ();
    string[] keys = {};
    for (var child = box.get_first_child (); child != null; child = child.get_next_sibling ()) {
        keys += ((Gtk.Label) child).label;
    }
    return string.joinv ("+", keys);
}

private string shortcut (Gtk.Widget view, string label) {
    foreach (var widget in all (view, typeof (ShortcutLabel))) {
        if (((ShortcutLabel) widget).label == label) {
            return keys_of ((ShortcutLabel) widget);
        }
    }
    error ("No row %s", label);
}

private string expected (string accel) {
    return Granite.accel_to_string (accel).replace (" + ", "+");
}

private void shortcuts_show_as_they_are_set () {
    new Settings ("org.gnome.desktop.wm.keybindings").set_strv ("close", { "<Super>q", "<Alt>F4" });
    new Settings ("org.gnome.settings-daemon.plugins.media-keys").set_string ("screensaver", "<Super>l");
    new Settings ("io.elementary.panel.keybindings").set_strv ("open-menu-notifications", { "" });

    var view = new ShortcutOverlay.ShortcutsView ();
    // The first of several bindings, and a binding stored as a single string
    assert_cmpstr (shortcut (view, "Close window:"), CompareOperator.EQ, expected ("<Super>q"));
    assert_cmpstr (shortcut (view, "Lock screen:"), CompareOperator.EQ, expected ("<Super>l"));
    assert_true (shortcut (view, "Close window:").contains ("+"));
    // Unset, and set to nothing
    assert_cmpstr (shortcut (view, "Cycle windows:"), CompareOperator.EQ, "Disabled");
    assert_cmpstr (shortcut (view, "Notifications Menu:"), CompareOperator.EQ, "Disabled");
}

// Gala's new key is the one shown, and the old one with an older Gala
private void the_new_workspace_key_follows_gala () {
    var settings = new Settings ("io.elementary.desktop.wm.keybindings");
    settings.set_strv ("switch-to-workspace-end", { "<Super>End" });
    settings.set_strv ("switch-to-workspace-last", { "<Super>F12" });
    var view = new ShortcutOverlay.ShortcutsView ();
    assert_cmpstr (shortcut (view, "Switch to new:"), CompareOperator.EQ, expected ("<Super>End"));

    var older = SettingsSchemaSource.get_default ().lookup ("test.older-gala.keybindings", true);
    assert_cmpstr (ShortcutOverlay.ShortcutsView.new_workspace_key (older), CompareOperator.EQ, "switch-to-workspace-last");
}

private void directions_are_shown_once_with_arrows () {
    var settings = new Settings ("io.elementary.desktop.wm.keybindings");
    settings.set_strv ("tiling-focus-left", { "<Super>Left" });
    // Changed to something that isn't an arrow: shown as it is
    settings.set_strv ("tiling-move-left", { "<Super>h" });
    settings.set_strv ("tiling-resize-left", { "" });

    var view = new ShortcutOverlay.ShortcutsView ();
    var focus = shortcut (view, "Focus neighbor:");
    var super_left = expected ("<Super>Left");
    assert_cmpstr (focus, CompareOperator.EQ, super_left.substring (0, super_left.last_index_of ("+") + 1) + "←↑↓→");
    assert_cmpstr (shortcut (view, "Swap with neighbor:"), CompareOperator.EQ, expected ("<Super>h"));
    assert_cmpstr (shortcut (view, "Resize:"), CompareOperator.EQ, "Disabled");
}

private void the_layout_switch_follows_the_keyboard_option () {
    var settings = new Settings ("org.gnome.desktop.input-sources");
    string[,] options = {
        { "grp:alt_caps_toggle", expected ("<Alt>Caps_Lock") },
        { "grp:alt_shift_toggle", expected ("<Alt><Shift>") },
        { "grp:alt_space_toggle", expected ("<Alt>space") },
        { "grp:shifts_toggle", expected ("Shift_L") + "+" + expected ("Shift_R") },
        { "grp:caps_toggle", Gtk.accelerator_get_label (Gdk.Key.Caps_Lock, 0) },
        { "grp:ctrl_alt_toggle", expected ("<Ctrl><Alt>") },
        { "grp:ctrl_shift_toggle", expected ("<Ctrl><Shift>") },
        { "grp:shift_caps_toggle", expected ("<Shift>Caps_Lock") }
    };

    for (var i = 0; i < options.length[0]; i++) {
        // Other options are passed over
        settings.set_strv ("xkb-options", { "compose:ralt", options[i, 0] });
        var view = new ShortcutOverlay.ShortcutsView ();
        // A key that accel_to_string leaves empty is not drawn
        var keys = options[i, 1].has_suffix ("+") ? options[i, 1].slice (0, -1) : options[i, 1];
        assert_cmpstr (shortcut (view, "Switch keyboard layout:"), CompareOperator.EQ, keys);
    }

    settings.set_strv ("xkb-options", { "compose:ralt" });
    var view = new ShortcutOverlay.ShortcutsView ();
    assert_cmpstr (shortcut (view, "Switch keyboard layout:"), CompareOperator.EQ, "Disabled");
}

private void the_window_links_to_keyboard_settings () {
    var application = new Gtk.Application (null, ApplicationFlags.NON_UNIQUE);
    try {
        application.register ();
    } catch (Error e) {
        error (e.message);
    }
    var window = new ShortcutOverlay.MainWindow (application);
    window.present ();
    settle (300);

    // A flat window, which themes can turn to glass
    assert_true (window.has_css_class ("glass"));
    assert_false (window.resizable);
    assert_cmpstr (window.title, CompareOperator.EQ, "Shortcuts");
    assert_cmpuint (all (window, typeof (ShortcutOverlay.ShortcutsView)).length, CompareOperator.EQ, 1);
    var link = (Gtk.LinkButton) all (window, typeof (Gtk.LinkButton))[0];
    assert_cmpstr (link.uri, CompareOperator.EQ, "settings://input/keyboard/shortcuts");
    window.destroy ();
}

private bool is_running (DBusConnection bus) {
    try {
        var reply = bus.call_sync (
            "org.freedesktop.DBus", "/org/freedesktop/DBus", "org.freedesktop.DBus", "NameHasOwner",
            new Variant ("(s)", "com.oculusdesktop.shortcut-overlay"), null, DBusCallFlags.NONE, -1
        );
        bool has;
        reply.get ("(b)", out has);
        return has;
    } catch (Error e) {
        error (e.message);
    }
}

private void wait_until_exited (Subprocess process) {
    var done = false;
    process.wait_async.begin (null, (obj, res) => {
        done = true;
    });
    var deadline = get_monotonic_time () + 10 * TimeSpan.SECOND;
    while (!done) {
        if (get_monotonic_time () > deadline) {
            process.force_exit ();
            error ("The overlay stayed open");
        }
        settle (20);
    }
}

private void running_it_again_closes_it () {
    try {
        var bus = Bus.get_sync (BusType.SESSION);
        // Not a terminal on standard input, as when the desktop starts it
        var launcher = new SubprocessLauncher (SubprocessFlags.STDIN_PIPE);
        var first = launcher.spawnv ({ overlay_path });

        var deadline = get_monotonic_time () + 10 * TimeSpan.SECOND;
        while (!is_running (bus)) {
            if (get_monotonic_time () > deadline) {
                error ("The overlay did not start");
            }
            settle (20);
        }
        settle (1000);

        var second = launcher.spawnv ({ overlay_path });
        wait_until_exited (second);
        wait_until_exited (first);
        assert_true (first.get_successful ());
        assert_true (second.get_successful ());
    } catch (Error e) {
        error (e.message);
    }
}

// The stand-in schemas the cases change
private const string[] CHANGED_SCHEMAS = {
    "org.gnome.desktop.wm.keybindings", "org.gnome.settings-daemon.plugins.media-keys", "org.gnome.desktop.input-sources",
    "io.elementary.panel.keybindings", "io.elementary.desktop.wm.keybindings"
};

// The fixture of the cases that set shortcuts: each starts from, and leaves, the default settings
private void reset_settings () {
    foreach (unowned var id in CHANGED_SCHEMAS) {
        var settings = new Settings (id);
        string[] keys = settings.settings_schema.list_keys ();
        foreach (unowned var key in keys) {
            settings.reset (key);
        }
    }
}

private void add_settings_case (TestSuite suite, string name, owned TestFixtureFunc test) {
    suite.add (new TestCase (name, reset_settings, (owned) test, reset_settings));
}

public static int main (string[] args) {
    // "--overlay PATH" is ours; the rest is for GLib.Test
    string[] rest = { args[0] };
    for (var i = 1; i < args.length; i++) {
        if (args[i] == "--overlay" && i + 1 < args.length) {
            overlay_path = args[++i];
        } else {
            rest += args[i];
        }
    }

    // A session bus of our own, up before any thread is started. up () takes the display and the runtime folder away
    // along with the session bus, so they are put back.
    string[] names = { "DISPLAY", "WAYLAND_DISPLAY", "XDG_RUNTIME_DIR" };
    string?[] before = {};
    foreach (unowned var name in names) {
        before += Environment.get_variable (name);
    }
    var bus = new TestDBus (TestDBusFlags.NONE);
    bus.up ();
    for (var i = 0; i < names.length; i++) {
        if (before[i] != null) {
            Environment.set_variable (names[i], before[i], true);
        }
    }
    // Nothing on the real system bus is reached either
    Environment.set_variable ("DBUS_SYSTEM_BUS_ADDRESS", bus.get_bus_address (), true);
    if (!Gtk.init_check ()) {
        bus.stop ();
        return 77;
    }

    unowned string[] test_args = rest;
    Test.init (ref test_args);
    Log.set_always_fatal (LogLevelFlags.LEVEL_ERROR | LogLevelFlags.LEVEL_CRITICAL);
    Granite.init ();

    var suite = new TestSuite ("overlay");
    add_settings_case (suite, "bindings", shortcuts_show_as_they_are_set);
    add_settings_case (suite, "new-workspace", the_new_workspace_key_follows_gala);
    add_settings_case (suite, "directions", directions_are_shown_once_with_arrows);
    add_settings_case (suite, "layout-switch", the_layout_switch_follows_the_keyboard_option);
    add_settings_case (suite, "window", the_window_links_to_keyboard_settings);
    if (overlay_path != null) {
        add_settings_case (suite, "toggle", running_it_again_closes_it);
    }
    TestSuite.get_root ().add_suite ((owned) suite);

    var result = Test.run ();
    // Stop the private bus without ending this process over its connections to it
    try {
        Bus.get_sync (BusType.SESSION).exit_on_close = false;
        Bus.get_sync (BusType.SYSTEM).exit_on_close = false;
    } catch (IOError e) {
        error ("%s", e.message);
    }
    bus.stop ();
    return result;
}
