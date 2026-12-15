# common-print-Brother.nix
{
  config,
  pkgs,
  lib,
  ...
}: let
  printerIp = "192.168.100.201";
in {
  # ----------------------
  # Brother MFC-T920DW – skener eSCL
  # ----------------------
  environment.etc."sane-config/airscan.conf".text = ''
    [devices]
    "Brother MFC-T920DW" = http://${printerIp}/eSCL, eSCL
  '';
}
