# nix-build      -> ./result/bin/yetistick
# ./result/bin/yetistick -m iso      grabar una imagen ISO en una memoria USB
# ./result/bin/yetistick -m format   formatear una memoria USB
# Las acciones de polkit solo se leen si el paquete está en environment.systemPackages.
{ pkgs ? import <nixpkgs> { } }:

let
  inherit (pkgs) lib;
  python = pkgs.python3.withPackages (ps: with ps; [ pygobject3 pyparted python-gnupg requests unidecode ]);
  # The write/format helpers run as root through pkexec, which clears PATH.
  tools = with pkgs; [ cdrkit coreutils dosfstools e2fsprogs exfatprogs gnupg ntfs3g parted python util-linux ];
in
pkgs.stdenv.mkDerivation {
  pname = "yetistick";
  version = "1.7.1";

  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [ ./yetistick ./yetistick-verify ./bin ./lib ./po ./share ];
  };

  nativeBuildInputs = with pkgs; [ gettext gobject-introspection wrapGAppsHook3 ];
  buildInputs = with pkgs; [ gtk3 polkit python udisks xapp ];

  dontBuild = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 -t $out/bin yetistick yetistick-verify bin/yetistick-write bin/yetistick-format
    install -Dm755 -t $out/lib/yetistick lib/yetistick.py lib/verify.py lib/raw_write.py lib/raw_format.py
    install -Dm644 -t $out/lib/yetistick lib/mountutils.py
    install -Dm644 -t $out/share/yetistick share/yetistick/*.ui
    install -Dm644 -t $out/share/applications share/applications/yetistick.desktop share/applications/yetistick-format.desktop
    install -Dm644 -t $out/share/polkit-1/actions share/polkit/*.policy
    install -Dm644 -t $out/share/kio/servicemenus share/kio/servicemenus/yetistick.desktop
    install -Dm644 -t $out/share/solid/actions share/solid/actions/yetistick-format.desktop
    install -Dm644 -t $out/share/icons/hicolor/scalable/apps share/icons/hicolor/scalable/apps/yetistick.svg
    install -Dm644 -t $out/share/icons/hicolor/scalable/status share/icons/hicolor/scalable/status/*.svg
    mkdir -p $out/share/locale/es/LC_MESSAGES
    msgfmt -o $out/share/locale/es/LC_MESSAGES/yetistick.mo po/es.po

    # /usr paths in scripts, Python and polkit exec.path point at this store path.
    find $out/bin $out/lib $out/share/polkit-1 -type f -exec \
      sed -i -E "s#/usr/(bin/yetistick|lib/yetistick|share/yetistick|share/locale)#$out/\1#g" {} +
    runHook postInstall
  '';

  preFixup = ''
    gappsWrapperArgs+=(--prefix PATH : ${lib.makeBinPath tools} --set-default LANGUAGE es)
  '';

  meta = {
    description = "Grabador de imágenes ISO y formateador de memorias USB de Yeti Linux";
    homepage = "https://github.com/LuckyToShine/yetistick";
    license = lib.licenses.gpl3Plus;
    mainProgram = "yetistick";
    platforms = lib.platforms.linux;
  };
}
