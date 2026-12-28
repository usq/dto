{
  description = "Example nix-darwin system flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-darwin.url = "github:nix-darwin/nix-darwin/master";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = inputs@{ self, nix-darwin, nixpkgs, home-manager }:
    let
      configuration = { pkgs, ... }: {
        # List packages installed in system profile. To search by name, run:
        # $ nix-env -qaP | grep wget
        environment.systemPackages = with pkgs; [
          neovim
          tmux
          ghostty-bin
          eza
          emacs31
          process-compose
          dust
          ncdu
          kind
          openssh
          gh
          direnv
        ];

        # Necessary for using flakes on this system.
        nix.settings.experimental-features = "nix-command flakes";

        # Set Git commit hash for darwin-version.
        system.configurationRevision = self.rev or self.dirtyRev or null;

        # Used for backwards compatibility, please read the changelog before changing.
        # $ darwin-rebuild changelog
        system.stateVersion = 6;

        # The platform the configuration will be used on.
        nixpkgs.hostPlatform = "aarch64-darwin";

        users.users.michaelconrads = {
          name = "michaelconrads";
          home = "/Users/michaelconrads";
        };

        home-manager.useGlobalPkgs = true;
        home-manager.backupFileExtension = "hm-bak";

        home-manager.users.michaelconrads = { config, ... }:
          let
            dtoFile = relativePath:
              config.lib.file.mkOutOfStoreSymlink
                "${config.home.homeDirectory}/dto/${relativePath}";
          in
          {
            home.stateVersion = "26.11";

            home.file.".tmux.conf".source = dtoFile "tmux/.tmux.conf";
            home.file.".spacemacs".source = dtoFile "emacs/.spacemacs";
            home.file.".vimrc".source = dtoFile "vim/.vimrc";
            home.file.".zshrc".source = dtoFile "zsh/.zshrc";
          };
      };
    in
    {
      # Build darwin flake using:
      # $ darwin-rebuild build --flake .#Rhea
      darwinConfigurations."Rhea" = nix-darwin.lib.darwinSystem {
        modules = [
          configuration
          home-manager.darwinModules.home-manager
        ];
      };
    };
}
