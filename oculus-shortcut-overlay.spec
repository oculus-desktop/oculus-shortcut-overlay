
Name:           oculus-shortcut-overlay
Version:        27.0
Release:        %autorelease -b 11
Summary:        Overlay that lists keyboard shortcuts
License:        GPL-3.0-or-later
URL:            https://github.com/oculus-desktop/oculus-shortcut-overlay
# This spec lives in the source repository; the archive is "git archive" of the released commit
Source0:        %{name}-%{version}.tar.gz

BuildRequires:  meson
BuildRequires:  xorg-x11-server-Xvfb
BuildRequires:  dbus-daemon
BuildRequires:  gcc
BuildRequires:  vala
BuildRequires:  gettext
BuildRequires:  desktop-file-utils
BuildRequires:  libappstream-glib
BuildRequires:  sassc
BuildRequires:  git
BuildRequires:  pkgconfig(gee-0.8)
BuildRequires:  pkgconfig(glib-2.0)
BuildRequires:  pkgconfig(gobject-2.0)
BuildRequires:  pkgconfig(granite-9)
BuildRequires:  pkgconfig(gtk4)
BuildRequires:  pkgconfig(marble-9)
# marble-9.vapi refers to Adw, which its devel package does not pull in
BuildRequires:  pkgconfig(libadwaita-1)
BuildRequires:  pkgconfig(pantheon-wayland-1)

%description
Shows the system's keyboard shortcuts on top of the screen.

It originated at elementary OS (https://github.com/elementary/shortcut-overlay)
and is now maintained by Oculus Desktop.

%prep
%autosetup

%build
%meson 
%meson_build

%install
%meson_install
%find_lang com.oculusdesktop.shortcut-overlay

%check
# as the repositories' CI runs them: a virtual X display, no accessibility bus, software rendering
export LANG=C.UTF-8 NO_AT_BRIDGE=1 GTK_A11Y=none GSK_RENDERER=cairo GSETTINGS_BACKEND=memory GDK_BACKEND=x11
export XDG_RUNTIME_DIR="$(mktemp -d)"
xvfb-run -a -s '-screen 0 1280x800x24' dbus-run-session -- meson test -C %{_vpath_builddir} --print-errorlogs --timeout-multiplier 3

%files -f com.oculusdesktop.shortcut-overlay.lang
%license LICENSE
%{_bindir}/com.oculusdesktop.shortcut-overlay
%{_datadir}/applications/com.oculusdesktop.shortcut-overlay.desktop
%{_metainfodir}/com.oculusdesktop.shortcut-overlay.metainfo.xml

%changelog
%autochangelog
