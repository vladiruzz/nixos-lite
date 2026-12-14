{ ... }:
let
  opts = [ "compress=lzo" "noatime" ];
in {
  disko.devices.disk.main = {
    type = "disk";
    device = "/dev/sda";
    content = {
      type = "gpt";
      partitions = {
        bios = { size = "1M"; type = "EF02"; priority = 1; };
        ESP = {
          size = "512M"; type = "EF00"; priority = 2;
          content = { type = "filesystem"; format = "vfat"; mountpoint = "/boot"; mountOptions = [ "umask=0077" ]; };
        };
        swap = { size = "4G"; priority = 3; content.type = "swap"; };
        root = {
          size = "100%";
          content = {
            type = "btrfs";
            extraArgs = [ "-f" ];
            subvolumes = {
              "/@" = { mountpoint = "/"; mountOptions = opts; };
              "/@home" = { mountpoint = "/home"; mountOptions = opts; };
              "/@nix" = { mountpoint = "/nix"; mountOptions = opts; };
              "/@log" = { mountpoint = "/var/log"; mountOptions = opts; };
            };
          };
        };
      };
    };
  };
}
