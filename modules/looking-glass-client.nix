{
  pkgs,
  openGLSupport ? true,
  eglSupport ? true,
  xorgSupport ? true,
  waylandSupport ? true,
  pipewireSupport ? true,
  pulseSupport ? true,
}:

let
  inherit (pkgs) lib stdenv fetchFromGitHub;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "looking-glass-client";
  version = "B7-826-236efcb1";

  src = fetchFromGitHub {
    owner = "gnif";
    repo = "LookingGlass";
    rev = "236efcb155f952f5d7d9fcd5891a3060ad254e68";
    hash = "sha256-NAfV4Z0RZp2IGBzVAFysm53aGMEReT03RIN+45TveUU=";
    fetchSubmodules = true;
  };

  patches = [ ./looking-glass-client-nanosvg-unvendor.diff ];

  nativeBuildInputs = [
    pkgs.cmake
    pkgs.pkg-config
    pkgs.wayland-scanner
  ];

  buildInputs = [
    pkgs.libx11
    pkgs.libGL
    pkgs.freefont_ttf
    pkgs.spice-protocol
    pkgs.expat
    pkgs.libbfd
    pkgs.nettle
    pkgs.fontconfig
    pkgs.libffi
    pkgs.nanosvg
    pkgs.fuse3
    pkgs.libunwind
    pkgs.elfutils
  ]
  ++ lib.optionals xorgSupport [
    pkgs.libxkbcommon
    pkgs.libxi
    pkgs.libxscrnsaver
    pkgs.libxinerama
    pkgs.libxcursor
    pkgs.libxpresent
    pkgs.libxext
    pkgs.libxrandr
    pkgs.libxdmcp
    pkgs.libxfixes
  ]
  ++ lib.optionals waylandSupport [
    pkgs.libxkbcommon
    pkgs.wayland
    pkgs.wayland-protocols
  ]
  ++ lib.optionals pipewireSupport [
    pkgs.pipewire
    pkgs.libsamplerate
  ]
  ++ lib.optionals pulseSupport [
    pkgs.pulseaudio
    pkgs.libsamplerate
  ];

  cmakeFlags = [
    "-DOPTIMIZE_FOR_NATIVE=OFF"
  ]
  ++ lib.optionals (!openGLSupport) [ "-DENABLE_OPENGL=no" ]
  ++ lib.optionals (!eglSupport) [ "-DENABLE_EGL=no" ]
  ++ lib.optionals (!xorgSupport) [ "-DENABLE_X11=no" ]
  ++ lib.optionals (!waylandSupport) [ "-DENABLE_WAYLAND=no" ]
  ++ lib.optionals (!pulseSupport) [ "-DENABLE_PULSEAUDIO=no" ]
  ++ lib.optionals (!pipewireSupport) [ "-DENABLE_PIPEWIRE=no" ];

  postUnpack = ''
    echo ${finalAttrs.version} > source/VERSION
    export sourceRoot="source/client"
  '';

  postInstall = ''
    mkdir -p $out/share/pixmaps
    cp $src/resources/lg-logo.png $out/share/pixmaps
  '';

  meta = {
    description = "KVM Frame Relay (KVMFR) implementation";
    longDescription = ''
      Looking Glass is an open source application that allows the use of a KVM
      (Kernel-based Virtual Machine) configured for VGA PCI Pass-through
      without an attached physical monitor, keyboard or mouse. This is the final
      step required to move away from dual booting with other operating systems
      for legacy programs that require high performance graphics.
    '';
    homepage = "https://looking-glass.io/";
    license = lib.licenses.gpl2Plus;
    mainProgram = "looking-glass-client";
    platforms = [ "x86_64-linux" ];
  };
})
