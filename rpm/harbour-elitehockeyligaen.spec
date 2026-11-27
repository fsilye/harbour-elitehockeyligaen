Name: harbour-elitehockeyligaen
Summary: Elitehockeyligaen (EHL) - tabell, kamper, statistikk og lag
Version: 1.0.0
Release: 1
License: MIT
URL: https://github.com/frankps/harbour-elitehockeyligaen
Source0: %{name}-%{version}.tar.gz
Requires: sailfishsilica-qt5 >= 0.10.9

# pure QML app - no debuginfo, gzip payload for maximum rpm compatibility
%define debug_package %{nil}
%define _binary_payload w9.gzdio

%description
Elitehockeyligaen (EHL) in Norwegian ice hockey: standings, match results,
match statistics, team information and scoring/assist statistics.
Data is fetched from the NIF Data API (data.nif.no).

The app updates data on start, polls for live match results while active,
and can be refreshed manually with pull-down.

%prep
%setup -q

%build
# nothing to compile - QML only app

%install
rm -rf %{buildroot}
mkdir -p %{buildroot}/usr/bin
mkdir -p %{buildroot}/usr/share/applications
mkdir -p %{buildroot}/usr/share/icons/hicolor/86x86/apps
mkdir -p %{buildroot}/usr/share/harbour-elitehockeyligaen

install -m 755 bin/harbour-elitehockeyligaen %{buildroot}/usr/bin/harbour-elitehockeyligaen
install -m 644 harbour-elitehockeyligaen.desktop %{buildroot}/usr/share/applications/harbour-elitehockeyligaen.desktop
install -m 644 icons/harbour-elitehockeyligaen.png %{buildroot}/usr/share/icons/hicolor/86x86/apps/harbour-elitehockeyligaen.png
cp -r qml %{buildroot}/usr/share/harbour-elitehockeyligaen/

%files
/usr/bin/harbour-elitehockeyligaen
/usr/share/applications/harbour-elitehockeyligaen.desktop
/usr/share/icons/hicolor/86x86/apps/harbour-elitehockeyligaen.png
/usr/share/harbour-elitehockeyligaen/qml

%changelog
* Fri Nov 27 2026 Frank PS <frankps@github> - 1.0.0
- Initial release: standings, results, match stats, teams, scoring/assist stats
- Live updates and manual refresh via NIF Data API (data.nif.no)
