/*-
 * Copyright (c) 2018 elementary LLC. (https://elementary.io)
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <http://www.gnu.org/licenses/>.
 */

public class ShortcutOverlay.ShortcutsView : Gtk.Box {
    private const string SCHEMA_WM = "org.gnome.desktop.wm.keybindings";
    private const string SCHEMA_GALA = "io.elementary.desktop.wm.keybindings";
    private const string SCHEMA_MEDIA = "org.gnome.settings-daemon.plugins.media-keys";
    private const string SCHEMA_MUTTER = "org.gnome.mutter.keybindings";
    private const string SCHEMA_PANEL = "io.elementary.panel.keybindings";

    // Gala renamed this key, as Mutter owns the old name. The Gala that is installed may be from either side of that.
    public static unowned string new_workspace_key (SettingsSchema gala) {
        return gala.has_key ("switch-to-workspace-end") ? "switch-to-workspace-end" : "switch-to-workspace-last";
    }

    construct {
        var windows_listbox = new Gtk.ListBox () {
            /* NONE will make screen reader announce "not selected" */
            selection_mode = BROWSE
        };

        var windows_header = new Granite.HeaderLabel (_("Windows")) {
            mnemonic_widget = windows_listbox
        };

        var windows_box = new Gtk.Box (VERTICAL, 0);
        windows_box.append (windows_header);
        windows_box.append (windows_listbox);

        windows_listbox.append (new ShortcutLabel.from_gsettings (_("Close window:"), SCHEMA_WM, "close"));
        windows_listbox.append (new ShortcutLabel.from_gsettings (_("Cycle windows:"), SCHEMA_WM, "switch-windows"));
        windows_listbox.append (new ShortcutLabel.from_gsettings (_("Toggle maximized:"), SCHEMA_WM, "toggle-maximized"));
        windows_listbox.append (new ShortcutLabel.from_gsettings (_("Hide or restore all windows:"), SCHEMA_GALA, "minimize-all"));
        windows_listbox.append (new ShortcutLabel.from_gsettings (_("Tile left:"), SCHEMA_MUTTER, "toggle-tiled-left"));
        windows_listbox.append (new ShortcutLabel.from_gsettings (_("Tile right:"), SCHEMA_MUTTER, "toggle-tiled-right"));
        windows_listbox.append (new ShortcutLabel.from_gsettings (_("Move to left workspace:"), SCHEMA_WM, "move-to-workspace-left"));
        windows_listbox.append (new ShortcutLabel.from_gsettings (_("Move to right workspace:"), SCHEMA_WM, "move-to-workspace-right"));
        windows_listbox.append (new ShortcutLabel.from_gsettings (_("Picture in Picture Mode:"), SCHEMA_GALA, "pip"));

        var workspaces_listbox = new Gtk.ListBox () {
            selection_mode = BROWSE
        };

        var workspaces_header = new Granite.HeaderLabel (_("Workspaces")) {
            mnemonic_widget = workspaces_listbox
        };

        var workspaces_box = new Gtk.Box (VERTICAL, 0);
        workspaces_box.append (workspaces_header);
        workspaces_box.append (workspaces_listbox);

        workspaces_listbox.append (new ShortcutLabel.from_gsettings (_("Multitasking View:"), SCHEMA_GALA, "toggle-multitasking-view"));
        workspaces_listbox.append (new ShortcutLabel.from_gsettings (_("Switch left:"), SCHEMA_WM, "switch-to-workspace-left"));
        workspaces_listbox.append (new ShortcutLabel.from_gsettings (_("Switch right:"), SCHEMA_WM, "switch-to-workspace-right"));
        workspaces_listbox.append (new ShortcutLabel.from_gsettings (_("Switch to first:"), SCHEMA_GALA, "switch-to-workspace-first"));
        var gala = SettingsSchemaSource.get_default ().lookup (SCHEMA_GALA, true);
        workspaces_listbox.append (new ShortcutLabel.from_gsettings (_("Switch to new:"), SCHEMA_GALA, new_workspace_key (gala)));
        workspaces_listbox.append (new ShortcutLabel.from_gsettings (_("Cycle workspaces:"), SCHEMA_GALA, "cycle-workspaces-next"));

        var input_settings = new GLib.Settings ("org.gnome.desktop.input-sources");
        var xkb_options = input_settings.get_strv ("xkb-options");

        string[] xkb_input_accels = {""};
        foreach (unowned string xkb_command in xkb_options) {
            switch (xkb_command) {
                case "grp:alt_caps_toggle":
                    xkb_input_accels = Granite.accel_to_string ("<Alt>Caps_Lock").split (" + ");
                    break;
                case "grp:alt_shift_toggle":
                    xkb_input_accels = Granite.accel_to_string ("<Alt><Shift>").split (" + ");
                    break;
                case "grp:alt_space_toggle":
                    xkb_input_accels = Granite.accel_to_string ("<Alt>space").split (" + ");
                    break;
                case "grp:shifts_toggle":
                    xkb_input_accels = {
                        Granite.accel_to_string ("Shift_L"),
                        Granite.accel_to_string ("Shift_R")
                    };
                    break;
                case "grp:caps_toggle":
                    xkb_input_accels = {Gtk.accelerator_get_label (Gdk.Key.Caps_Lock, 0)};
                    break;
                case "grp:ctrl_alt_toggle":
                    xkb_input_accels = Granite.accel_to_string ("<Ctrl><Alt>").split (" + ");
                    break;
                case "grp:ctrl_shift_toggle":
                    xkb_input_accels = Granite.accel_to_string ("<Ctrl><Shift>").split (" + ");
                    break;
                case "grp:shift_caps_toggle":
                    xkb_input_accels = Granite.accel_to_string ("<Shift>Caps_Lock").split (" + ");
                    break;
            }

            if (xkb_input_accels[0] != "") {
                break;
            }
        }

        var system_listbox = new Gtk.ListBox () {
            selection_mode = BROWSE
        };

        var system_header = new Granite.HeaderLabel (_("System")) {
            mnemonic_widget = system_listbox
        };

        var system_box = new Gtk.Box (VERTICAL, 0);
        system_box.append (system_header);
        system_box.append (system_listbox);

        system_listbox.append (new ShortcutLabel.from_gsettings (_("Applications Menu:"), SCHEMA_GALA, "panel-main-menu"));
        system_listbox.append (new ShortcutLabel.from_gsettings (_("Notifications Menu:"), SCHEMA_PANEL, "open-menu-notifications"));
        system_listbox.append (new ShortcutLabel.from_gsettings (_("Cycle display mode:"), SCHEMA_MUTTER, "switch-monitor"));
        system_listbox.append (new ShortcutLabel.from_gsettings (_("Zoom in:"), SCHEMA_GALA, "zoom-in"));
        system_listbox.append (new ShortcutLabel.from_gsettings (_("Zoom out:"), SCHEMA_GALA, "zoom-out"));
        system_listbox.append (new ShortcutLabel.from_gsettings (_("Lock screen:"), SCHEMA_MEDIA, "screensaver"));
        system_listbox.append (new ShortcutLabel.from_gsettings (_("Log out:"), SCHEMA_MEDIA, "logout"));
        system_listbox.append (new ShortcutLabel (_("Switch keyboard layout:"), xkb_input_accels));
        system_listbox.append (new ShortcutLabel.from_gsettings (_("Toggle on-screen keyboard:"), SCHEMA_MEDIA, "on-screen-keyboard"));
        system_listbox.append (new ShortcutLabel.from_gsettings (_("Toggle screen reader:"), SCHEMA_MEDIA, "screenreader"));

        var screenshots_listbox = new Gtk.ListBox () {
            selection_mode = BROWSE
        };

        var screenshots_header = new Granite.HeaderLabel (_("Screenshots")) {
            mnemonic_widget = screenshots_listbox
        };

        var screenshots_box = new Gtk.Box (VERTICAL, 0);
        screenshots_box.append (screenshots_header);
        screenshots_box.append (screenshots_listbox);

        screenshots_listbox.append (new ShortcutLabel.from_gsettings (_("Grab the whole screen:"), SCHEMA_GALA, "screenshot"));
        screenshots_listbox.append (new ShortcutLabel.from_gsettings (_("Copy the whole screen to clipboard:"), SCHEMA_GALA, "screenshot-clip"));
        screenshots_listbox.append (new ShortcutLabel.from_gsettings (_("Grab the current window:"), SCHEMA_GALA, "window-screenshot"));
        screenshots_listbox.append (new ShortcutLabel.from_gsettings (_("Copy the current window to clipboard:"), SCHEMA_GALA, "window-screenshot-clip"));
        screenshots_listbox.append (new ShortcutLabel.from_gsettings (_("Select an area to grab:"), SCHEMA_GALA, "area-screenshot"));
        screenshots_listbox.append (new ShortcutLabel.from_gsettings (_("Copy an area to clipboard:"), SCHEMA_GALA, "area-screenshot-clip"));

        var tiling_listbox = new Gtk.ListBox () {
            selection_mode = BROWSE
        };

        var tiling_header = new Granite.HeaderLabel (_("Auto-Tiling")) {
            mnemonic_widget = tiling_listbox
        };

        var tiling_box = new Gtk.Box (VERTICAL, 0);
        tiling_box.append (tiling_header);
        tiling_box.append (tiling_listbox);

        tiling_listbox.append (new ShortcutLabel.from_gsettings (_("Tile this workspace:"), SCHEMA_GALA, "tiling-toggle"));
        tiling_listbox.append (new ShortcutLabel.from_gsettings (_("Float or tile window:"), SCHEMA_GALA, "tiling-float"));
        tiling_listbox.append (new ShortcutLabel.from_gsettings (_("Flip split:"), SCHEMA_GALA, "tiling-flip"));
        tiling_listbox.append (new ShortcutLabel.from_gsettings (_("Stack or unstack window:"), SCHEMA_GALA, "tiling-stack"));
        tiling_listbox.append (new ShortcutLabel.from_gsettings (_("Next stacked window:"), SCHEMA_GALA, "tiling-stack-next"));
        tiling_listbox.append (new ShortcutLabel.from_gsettings (_("Previous stacked window:"), SCHEMA_GALA, "tiling-stack-previous"));
        tiling_listbox.append (new ShortcutLabel (_("Focus neighbor:"), directional_accels ("tiling-focus-left")));
        tiling_listbox.append (new ShortcutLabel (_("Swap with neighbor:"), directional_accels ("tiling-move-left")));
        tiling_listbox.append (new ShortcutLabel (_("Resize:"), directional_accels ("tiling-resize-left")));

        var column_start = new Gtk.Box (VERTICAL, 24);
        column_start.append (windows_box);
        column_start.append (workspaces_box);

        var column_end = new Gtk.Box (VERTICAL, 24);
        column_end.append (system_box);
        column_end.append (screenshots_box);
        column_end.append (tiling_box);

        spacing = 48;
        append (column_start);
        append (new Gtk.Separator (Gtk.Orientation.VERTICAL));
        append (column_end);
    }

    /**
     * The four directional shortcuts share their modifiers, so one row shows them once with the arrow keys.
     * `left_key` is the binding for the left arrow; if it was changed to something that isn't an arrow, that
     * binding is shown as it is.
     */
    private static string[] directional_accels (string left_key) {
        var values = new Settings (SCHEMA_GALA).get_strv (left_key);
        if (values.length == 0 || values[0] == "") {
            return {""};
        }

        if (!values[0].has_suffix ("Left")) {
            return Granite.accel_to_string (values[0]).split (" + ");
        }

        var parts = Granite.accel_to_string (values[0]).split (" + ");
        parts[parts.length - 1] = "←↑↓→";
        return parts;
    }
}
