{
  git,
  lib,
  libgit2,
  noto-fonts-cjk-sans,
  pkg-config,
  ps,
  rustPlatform,
  sources,
  stdenv,
  zlib,
  ...
}:
rustPlatform.buildRustPackage {
  inherit (sources.herdr-nvim) pname src;

  version = lib.removePrefix "v" sources.herdr-nvim.version;

  cargoLock = sources.herdr-nvim.cargoLock."Cargo.lock";

  # nixpkgs' cargo setup hook sets LIBGIT2_NO_VENDOR, so libgit2-sys links the
  # system libgit2 through pkg-config instead of building its own.
  buildInputs = [
    libgit2
    zlib
  ];

  # Run the unit tests only: the integration tests under tests/ spawn nvim
  # daemons and read the process table, which the build sandbox doesn't allow.
  cargoTestFlags = [ "--bins" ];

  # These need the plugin's own git checkout or a readable process table.
  checkFlags = [
    # cspell:disable-next-line
    "--skip=agentfiles::claude::tests::finds_the_log_by_this_processs_record_and_none_without_a_log"
    "--skip=daemon::registry::tests::gc_removes_orphan_entries_and_keeps_known_tabs"
    "--skip=daemon::tests::a_missing_nvim_names_the_nvim_bin_setting"
    "--skip=picker::tests::fff_end_to_end_over_this_repo"
  ];

  # Keep doc/ at the top level for Neovim's :help instead of moving it to share/.
  forceShare = [
    "info"
    "man"
  ];

  meta = with lib; {
    description = "Neovim sidebar with agent annotations for herdr";
    homepage = "https://github.com/ChmaraX/herdr-nvim";
    license = licenses.mit;
    mainProgram = "herdr-nvim";
    platforms = platforms.unix;
  };

  nativeBuildInputs = [ pkg-config ];

  # Tests run git and ps on scratch repositories and processes.
  nativeCheckInputs = [
    git
    ps
  ];

  # One output serves both halves: the herdr plugin (herdr-plugin.toml and
  # bin/herdr-nvim, linked with `herdr plugin link`) and the Neovim plugin
  # (lua/, plugin/ and doc/, added to Nixvim's extraPlugins).
  postInstall = ''
    install -Dm444 -t $out herdr-plugin.toml
    cp -r doc lua plugin $out/
  '';

  # Off macOS, merman-export ignores fontconfig and scans only the FHS font
  # directories, which NixOS lacks, so mermaid previews find no fonts at all.
  postPatch = lib.optionalString stdenv.hostPlatform.isLinux ''
    substituteInPlace src/app/mermaid.rs \
      --replace-fail '.with_system_fonts(true)' \
        '.with_system_fonts(true).with_font_dir("${noto-fonts-cjk-sans}/share/fonts")'
  '';
}
