{
  lib,
  main-monitor,
  side-monitor,
  ...
}: {
  wayland.windowManager.hyprland = {
    enable = true;
    package = null;
    portalPackage = null;
    configType = "lua";
    settings.workspace_rule = lib.concatLists (lib.mapAttrsToList
      (monitor: map (workspace: {inherit workspace monitor;}))
      {
        ${main-monitor} = ["1" "5"];
        ${side-monitor} = ["2" "3" "4"];
      });
    extraConfig = builtins.readFile ./config/hyprland.lua;
  };

  programs.waybar = {
    enable = true;
    settings.mainBar = {
      layer = "top";
      position = "top";
      modules-left = ["hyprland/workspaces"];
      modules-right = ["battery" "tray" "clock"];
      tray = {
        icon-size = 16;
        spacing = 8;
      };
      battery = {
        format = "{capacity}%";
        format-charging = "⚡ {capacity}%";
        states = {
          warning = 30;
          critical = 15;
        };
      };
    };
  };
}
