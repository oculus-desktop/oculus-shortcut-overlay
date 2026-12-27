/*-
 * Copyright 2017–2022 elementary, Inc. (https://elementary.io)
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

public class ShortcutOverlay.MainWindow : Gtk.Window, PantheonWayland.ExtendedBehavior {
    public MainWindow (Gtk.Application application) {
        Object (
            application: application,
            resizable: false,
            title: _("Shortcuts")
        );
    }

    construct {
        var shortcuts_view = new ShortcutsView ();

        var settings_button = new Gtk.LinkButton.with_label ("settings://input/keyboard/shortcuts", _("Keyboard Settings…")) {
            halign = Gtk.Align.END
        };

        var box = new Granite.Box (VERTICAL, DOUBLE);
        box.add_css_class ("shortcuts");
        box.append (shortcuts_view);
        box.append (settings_button);
        var header = new Gtk.HeaderBar ();
        header.add_css_class (Granite.STYLE_CLASS_FLAT);
        header.add_css_class (Granite.STYLE_CLASS_DEFAULT_DECORATION);

        // A flat window, which Stained Glass turns to glass: the header bar is part of the page
        titlebar = new Gtk.Grid () { visible = false };
        var page = new Marble.FlatPage ();
        page.append (header);
        page.append (box);
        child = page;

        child.realize.connect (() => {
            connect_to_shell ();
            set_keep_above ();
            make_centered ();
        });
    }
}
