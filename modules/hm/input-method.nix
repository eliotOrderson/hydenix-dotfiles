{
  config,
  pkgs,
  inputs,
  lib,
  ...
}:

let
  cfg = config.hydenix.hm.inputMethod.voiceInput;
in
{
  options.hydenix.hm.inputMethod.voiceInput.enable = lib.mkOption {
    type = lib.types.bool;
    default = true;
    description = "Enable fcitx5-vinput voice input.";
  };

  config = {
    i18n.inputMethod = {
      enable = true;
      type = "fcitx5";
      fcitx5.waylandFrontend = true;
      fcitx5.addons =
        with pkgs;
        [
          # theme
          fcitx5-nord
          fcitx5-fluent

          (fcitx5-rime.override {
            rimeDataPkgs = [
              pkgs.unstable.rime-wanxiang
            ];
          })
        ]
        ++ lib.optionals cfg.enable [
          # voices input
          inputs.fcitx5-vinput.packages.${pkgs.stdenv.hostPlatform.system}.fcitx5-vinput
        ];
    };

    systemd.user.services.vinput-daemon = lib.mkIf cfg.enable {
      Unit = {
        Description = "fcitx5-vinput daemon";
        After = [ "graphical-session.target" ];
        PartOf = [ "graphical-session.target" ];
      };
      Service = {
        ExecStart = "${
          inputs.fcitx5-vinput.packages.${pkgs.stdenv.hostPlatform.system}.fcitx5-vinput
        }/bin/vinput-daemon";
        # config.json keeps api_key as ${OPENROUTER_API_KEY}; the system sops template
        # renders the dotenv file at boot (host SSH key). The leading "-" keeps it
        # optional so machines without the secret still start (local fallback).
        EnvironmentFile = "-/run/secrets/rendered/openrouter_api_key";
        Restart = "on-failure";
      };
      Install = {
        WantedBy = [ "graphical-session.target" ];
      };
    };
  };
}
