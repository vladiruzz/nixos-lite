{ lib, config, ... }:
{
  assertions = map (mount: {
    assertion = (config.fileSystems.${mount}.fsType or "") == "btrfs";
    message = "NixOS Lite requires Btrfs at ${mount}.";
  }) [ "/" "/home" "/nix" "/var/log" ];
  fileSystems = lib.genAttrs [ "/" "/home" "/nix" "/var/log" ] (_: {
    options = [ "compress=lzo" "noatime" ];
  });
}
