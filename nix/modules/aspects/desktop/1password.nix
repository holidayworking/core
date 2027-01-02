{
  den.aspects.desktop =
    { user, ... }:
    {
      nixos.programs._1password-gui = {
        enable = true;

        polkitPolicyOwners = [ user.userName ];
      };

      darwin = {
        managedPreferences."com.1password.1password"."updates.autoUpdate" = false;

        programs._1password-gui.enable = true;
      };
    };
}
