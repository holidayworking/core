{
  den.aspects.desktop = {
    os = { pkgs, ... }: { fonts.packages = [ pkgs.local.firple ]; };

    nixos =
      { lib, config, ... }:
      {
        fonts.fontconfig = {
          defaultFonts = {
            monospace = [
              "Noto Sans Mono CJK JP"
              "Noto Color Emoji"
            ];

            sansSerif = [
              "Noto Sans CJK JP"
              "Noto Color Emoji"
            ];

            serif = [
              "Noto Serif CJK JP"
              "Noto Color Emoji"
            ];
          };

          # fontconfig's bundled system-ui list puts Noto Sans CJK KR first among
          # the installed candidates, so UI text (Chrome's tab strip and address
          # bar) gets Korean glyphs. Prefer the sans-serif defaults instead.
          localConf = ''
            <?xml version="1.0"?>
            <!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
            <fontconfig>
              <alias>
                <family>system-ui</family>
                <prefer>
                  ${lib.concatMapStrings (
                    family: "<family>${family}</family>"
                  ) config.fonts.fontconfig.defaultFonts.sansSerif}
                </prefer>
              </alias>
            </fontconfig>
          '';
        };
      };
  };
}
