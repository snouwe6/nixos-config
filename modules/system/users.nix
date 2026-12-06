# snouwe (sudo via wheel) and an AI-agent account: own password, SSH key login on localhost, NOPASSWD sudo.
{ pkgs, ... }:

{
  users.users.snouwe = {
    isNormalUser = true;
    description = "snouwe";
    shell = pkgs.zsh;
    extraGroups = [ "wheel" "networkmanager" "audio" "video" ];
  };
  security.sudo.wheelNeedsPassword = true;

  # Effectively a second root account (NOPASSWD sudo): keep its password strong.
  # Only safe on a trusted, physically secure machine.
 # Claude in snouwe's session reaches the agent account by key, like the VMs.
  users.users.agent.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKrEytxRyOT1uw6BiYH3OhcfDxMS+2KNRZdCY4V0dwZR claude->agent@localhost"
  ];
  services.openssh = {
    enable = true;
    listenAddresses = [ { addr = "127.0.0.1"; port = 22; } ];  # localhost only
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
  }; 
 
 users.users.agent = {
    isNormalUser = true;
    description = "AI agent";
    shell = pkgs.zsh;
    # Password set by hand (sudo passwd agent), never stored in this repo. Claude logs in by SSH key only.
  };
  security.sudo.extraRules = [
    {
      users = [ "agent" ];
      commands = [ { command = "ALL"; options = [ "NOPASSWD" ]; } ];
    }
  ];
}
