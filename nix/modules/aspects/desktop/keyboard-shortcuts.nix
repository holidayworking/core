{
  den.aspects.desktop.darwin =
    { lib, config, ... }:
    let
      user = lib.escapeShellArg config.system.primaryUser;

      asUser = cmd: ''launchctl asuser "$(id -u -- ${user})" sudo --user=${user} -- ${cmd}'';

      mkHotKey = enabled: parameters: {
        inherit enabled;

        value = {
          inherit parameters;
          type = "standard";
        };
      };

      # IDs from `defaults read com.apple.symbolichotkeys AppleSymbolicHotKeys`;
      # parameters are [ character, key code, modifier mask ].
      # system.defaults would replace the whole dictionary, dropping shortcuts
      # changed in System Settings, so merge the entries with -dict-add.
      hotKeys = {
        # Show Spotlight search (⌘Space)
        "64" = mkHotKey false [
          32
          49
          1048576
        ];

        # Switch to Desktop 1 (⌃1)
        "118" = mkHotKey true [
          65535
          18
          262144
        ];
      };

      hotKeyArgs = lib.concatMapAttrsStringSep " " (
        id: hotKey:
        "${lib.escapeShellArg id} ${lib.escapeShellArg (lib.generators.toPlist { escape = true; } hotKey)}"
      ) hotKeys;
    in
    {
      system.activationScripts.postActivation.text = ''
        echo "applying keyboard shortcuts..." >&2
        ${asUser "defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add ${hotKeyArgs}"}
        ${asUser "/System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u"}
      '';
    };
}
