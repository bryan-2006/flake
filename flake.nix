{
  description = "Bryan's nix-darwin system flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-darwin.url = "github:nix-darwin/nix-darwin/master";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    nix-homebrew.url = "github:zhaofengli/nix-homebrew";
  };

  outputs = inputs@{ self, nix-darwin, nixpkgs, nix-homebrew }:
  let
    configuration = { pkgs, ... }: {
	
      nixpkgs.config.allowUnfree = true;

      # List packages installed in system profile. To search by name, run:
      # $ nix-env -qaP | grep wget
      environment.systemPackages = with pkgs;
        [
          fd 
          fzf 
          lazygit 
          ripgrep
          bat
          pnpm
          neocities
          ghostty-bin
          neovim
          vscode
          gh
          caddy
          whatsapp-for-mac
          google-chrome
          btop
          nodejs_22
	        python313
	        blesh
          fastfetch
          weechat
          nerd-fonts.jetbrains-mono
        ];

      homebrew = 
		  {
		  enable = true;
		  casks = 
			  [
			    "unity-hub"
          "steam"
          "krita"
      	  "qt-creator"
          "beamer"
          "firefox"
          "font-rajdhani"
          "font-share-tech-mono"
          "rectangle"
			  ];
		  brews = 
		    [
		      "qt"
		      "mas"
		      "cmake"
          "ninja"
          "zsh-autosuggestions"
		    ];
		
		  # For Mac App Store applications use mas
		  # Get app ID from page or $ mas search <Name>
		  masApps = 
		    { 
		      # Xcode = 497799835;
		    };
		  
		  onActivation.cleanup = "zap";
		  onActivation.autoUpdate = true;
		  onActivation.upgrade = true;
		  };

      # Necessary for using flakes on this system.
      nix.settings.experimental-features = "nix-command flakes";

      # Enable alternative shell support in nix-darwin.
      # programs.fish.enable = true;

      # Set Git commit hash for darwin-version.
      system.configurationRevision = self.rev or self.dirtyRev or null;

      # Used for backwards compatibility, please read the changelog before changing.
      # $ darwin-rebuild changelog
      system.stateVersion = 6;

      # The platform the configuration will be used on.
      nixpkgs.hostPlatform = "aarch64-darwin";

      # touchID for sudo
      security.pam.services.sudo_local.touchIdAuth = true;
      
      # system default settings (use mynixos.com for hierarchical options)
      system.defaults =
	    {
	      dock.autohide = true;
	      dock.persistent-apps = 
	      [
	        "/System/Volumes/Preboot/Cryptexes/App/System/Applications/Safari.app"
	        "${pkgs.vscode}/Applications/Visual Studio Code.app"
	        "${pkgs.ghostty-bin}/Applications/Ghostty.app"
	        "/System/Applications/Messages.app"
	        "/System/Applications/Mail.app"
	        # "${pkgs.discord}/Applications/Discord.app"
	        "/System/Applications/iPhone Mirroring.app"
	        "/System/Applications/Calendar.app"
	        "/System/Applications/System Settings.app"
	      ];
	      finder.FXPreferredViewStyle = "clmv";
	      loginwindow.GuestEnabled = false;
	      NSGlobalDomain.AppleInterfaceStyle = "Dark";
	      NSGlobalDomain.KeyRepeat = 2;
	      screencapture.location = "~/Pictures/screenshots";
	      trackpad.Clicking = true;
	      trackpad.TrackpadThreeFingerDrag = true;
	      trackpad.TrackpadRightClick = true;
	    };

      programs.bash = 
      {
        enable = true;
        interactiveShellInit = ''
          source -- "$(blesh-share)/ble.sh" --attach=none
          [[ ! ''${BLE_VERSION-} ]] || ble-attach
        '';
      };

      programs.zsh = 
      {
        enable = true;

        enableAutosuggestions = true;
        enableSyntaxHighlighting = true;

        #interactiveShellInit = ''
        #  ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=8"
        #'';
      };
  };
  in
  {
    # Build darwin flake using:
    # $ darwin-rebuild build --flake .#Bryans-MacBook-Pro
    darwinConfigurations."Bryans-MacBook-Pro" = nix-darwin.lib.darwinSystem {
      modules = 
	    [
	      configuration
	      nix-homebrew.darwinModules.nix-homebrew
	      {
	        system.primaryUser = "bryan";
	        nix-homebrew = {
	          enable = true;
	          enableRosetta = true;
	          user = "bryan";  
	        };
	      } 
	    ];
    };
  };
}
