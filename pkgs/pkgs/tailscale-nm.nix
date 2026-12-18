{
  callPackage,
  fetchFromGitHub,
  withPlasma ? true,
}: let
  src = fetchFromGitHub {
    owner = "jaanonim";
    repo = "networkmanager-tailscale";
    rev = "856af27088019c0d8896d03191b76ec2f42baea8";
    hash = "sha256-mztHq8z49F5Cave83YOSCV8VkiisOWfSOuCeVHf+aQU=";
  };
in
  (callPackage "${src}/package.nix" {
    inherit withPlasma;
  }).overrideAttrs (old: {
    pname = "tailscale-nm";
    name = "tailscale-nm";
  })
