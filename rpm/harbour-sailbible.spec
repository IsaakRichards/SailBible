# Built from the source tree: rpmbuild -bb --define "_srcdir $PWD" rpm/harbour-sailbible.spec
# The app is pure QML run by sailfish-qml, so one noarch package fits every
# Sailfish OS phone (aarch64 and armv7hl alike).

%{!?app_version: %global app_version 1.0.0}
%{!?app_release: %global app_release 1}

# Gzip payloads install on every Sailfish OS release.
%define _binary_payload w9.gzdio
%define _source_payload w9.gzdio
%define _build_id_links none
%define __os_install_post %{nil}

Name:       harbour-sailbible
Version:    %{app_version}
Release:    %{app_release}
Summary:    King James Bible with the One Year Bible reading plan
License:    MIT
URL:        https://github.com/IsaakRichards/SailBible
BuildArch:  noarch
Requires:   sailfishsilica-qt5 >= 0.10.9
Requires:   libsailfishapp-launcher
Requires:   qt5-qtdeclarative-import-localstorage

%description
A simple King James Version Bible reader for Sailfish OS with the daily
One Year Bible reading plan from bibleinayearonline.com: Old Testament,
New Testament, Psalms and Proverbs every day, with progress tracking.

%prep

%build

%install
rm -rf %{buildroot}
mkdir -p %{buildroot}%{_datadir}/%{name}
cp -r %{_srcdir}/qml %{buildroot}%{_datadir}/%{name}/qml
install -D -m 644 %{_srcdir}/%{name}.desktop %{buildroot}%{_datadir}/applications/%{name}.desktop
for size in 86x86 108x108 128x128 172x172; do
    install -D -m 644 %{_srcdir}/icons/$size/%{name}.png \
        %{buildroot}%{_datadir}/icons/hicolor/$size/apps/%{name}.png
done

%files
%defattr(-,root,root,-)
%{_datadir}/%{name}
%{_datadir}/applications/%{name}.desktop
%{_datadir}/icons/hicolor/*/apps/%{name}.png
