{
  self,
  inputs,
  ...
}:
{
  flake.nixosModules.steam =
    {
      pkgs,
      ...
    }:
    {

      # 1. Enable Bluetooth and set controller mode
      # hardware.bluetooth = {
      #   enable = true;
      #   powerOnBoot = true;
      #   settings = {
      #     General = {
      #       Enable = "Source,Sink,Media,Socket";
      #       Experimental = true;
      #       AutoEnable = true;
      #       ControllerMode = "bredr"; # Often helps stabilize DualSense connections
      #     };
      #   };
      # };

      # 2. Enable Steam (includes steam-hardware rules)
      # programs.steam.enable = true;
      hardware.steam-hardware.enable = true;
      programs.steam = {
        enable = true;
        # remotePlay.openFirewall = true;
        # dedicatedServer.openFirewall = true;
        # extraCompatPackages = with pkgs; [
        #   proton-ge-bin
        # ];
      };
      programs.gamemode.enable = true;

      # 3. Enable uinput for Steam Input
      hardware.uinput.enable = true;

      # 4. Udev rules for DualSense over Bluetooth and USB
      services.udev.extraRules = ''
        # PS5 DualSense controller over USB hidraw
        # KERNEL=="hidraw*", ATTRS{idVendor}=="054c", ATTRS{idProduct}=="0ce6", MODE="0660", TAG+="uaccess"
        # PS5 DualSense controller over Bluetooth hidraw
        KERNEL=="hidraw*", KERNELS=="*054C:0CE6*", MODE="0660", TAG+="uaccess"
        # Steam Input uinput access
        KERNEL=="uinput", SUBSYSTEM=="misc", TAG+="uaccess"
      '';

      users.users.lucasfcnunes.extraGroups = [ "input" ];
      environment.systemPackages = with pkgs; [
        # steam
        # gamemode
        SDL2
      ];
    };
  flake.nixosModules.steam-aw16lucasfcnunes =
    {
      config,
      ...
    }:
    {
      imports = [
        self.nixosModules.steam
      ];
      disko.devices.disk.lun-0.content.partitions.gaming = {
        label = "${config.networking.hostId}-gaming";
        size = "200G";
        priority = 1001;
        content = {
          type = "filesystem";
          format = "btrfs";
          mountpoint = "/games";
        };
      };
      systemd.tmpfiles.rules = [
        "d /games/SteamLibrary 0755 lucasfcnunes users - -"
      ];
    };
}
