# Users: snouwe (sudo with password) and agent (NOPASSWD sudo, used by Claude over a localhost SSH key).
{ pkgs, ... }:

{
  users.users.snouwe = {
    isNormalUser = true;
    description = "snouwe";
    shell = pkgs.zsh;
    extraGroups = [
      "wheel"
      "networkmanager"
      "audio"
      "video"
    ];
  };
  security.sudo.wheelNeedsPassword = true;

  # agent is effectively a second root account: its password is set by hand (sudo passwd agent),
  # never stored here, and kept strong. Claude logs in only with the key below.
  users.users.agent = {
    isNormalUser = true;
    description = "AI agent";
    shell = pkgs.zsh;
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKrEytxRyOT1uw6BiYH3OhcfDxMS+2KNRZdCY4V0dwZR claude->agent@localhost"
    ];
  };
  security.sudo.extraRules = [
    {
      users = [ "agent" ];
      commands = [
        {
          command = "ALL";
          options = [ "NOPASSWD" ];
        }
      ];
    }
  ];

  # SSH only on localhost and only with keys: nothing on the network can log in.
  services.openssh = {
    enable = true;
    listenAddresses = [
      {
        addr = "127.0.0.1";
        port = 22;
      }
    ];
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
  };
}
