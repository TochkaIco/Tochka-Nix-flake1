{ config, pkgs, inputs, ... }:

let
  spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};
in
{
  # Basic user information
  home.username = "tochka";
  home.homeDirectory = "/home/tochka";

  home.stateVersion = "26.05";
 
  home.sessionVariables = {
    HYPRCURSOR_THEME = "Bibata-Modern-Classic";
    HYPRCURSOR_SIZE = "24";
    XCURSOR_THEME = "Bibata-Modern-Classic";
    XCURSOR_SIZE = "24";
  };

  # Keeps your pointer cursor synced automatically
  home.pointerCursor = {
    enable = true;
    gtk.enable = true;
    x11.enable = true;
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Classic";
    size = 24;
  }; 

  gtk = {
    enable = true;
    iconTheme = {
    package = pkgs.adwaita-icon-theme;
    name = "Adwaita";
    };
  };

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      # Default browser
      "text/html" = "firefox.desktop";
      "x-scheme-handler/http" = "firefox.desktop";
      "x-scheme-handler/https" = "firefox.desktop";
      "x-scheme-handler/about" = "firefox.desktop";
      "x-scheme-handler/unknown" = "firefox.desktop";
    };
  };

  wayland.windowManager.hyprland.settings = {
    bind = [
      "SUPER, T, exec, foot"
      "SUPER SHIFT, S, exec, grim -g \"$(slurp)\" - | satty --filename - --fullscreen"
    ];
  };

  # SSH
  xdg.configFile.".ssh/config" = {
    text = ''
Host ssh-git.tochkaico.org
    User git
    Port 2222
    ProxyCommand cloudflared access ssh --hostname %h
    '';
    force = true;
  };

  # Vesktop
  xdg.configFile."vesktop/settings.json" = {
    text = ''
      {
        minimizeToTray = true;
        "discordBranch": "stable",
        "minimizeToTray": true,
        "arRPC": true,
        "spellCheckLanguages": [
          "en-US",
          "en",
          "sv",
          "sv-SE",
          "ru"
        ],
        "splashColor": "rgb(220, 232, 230)",
        "splashBackground": "rgb(19, 27, 26)"
      }
    '';
    force = true;
  };

  # Vesktop Settings
  xdg.configFile."vesktop/settings/settings.json" = {
    text = ''
      {
        "autoUpdate": true,
        "autoUpdateNotification": true,
        "useQuickCss": true,
        "themeLinks": [],
        "eagerPatches": false,
        "enabledThemes": [
          "caelestia.theme.css"
        ],
        "enableReactDevtools": false,
        "frameless": false,
        "transparent": true,
        "winCtrlQ": false,
        "windowsMaterial": "none",
        "disableMinSize": false,
        "winNativeTitleBar": false,
        "language": "sv-SE",
        "plugins": {
          "CrashHandler": { "enabled": true },
          "WebKeybinds": { "enabled": true },
          "WebScreenShareFixes": { "enabled": true },
          "ConcatenatedComponentExtractor": { "enabled": true },
          "DisableDeepLinks": { "enabled": true },
          "SupportHelper": { "enabled": true },
          "WebContextMenus": { "enabled": true },
          "BadgeAPI": { "enabled": true },
          "AlwaysExpandRoles": { "enabled": true },
          "CopyFileContents": { "enabled": true },
          "AddAttachments": { "enabled": true },
          "BetterUploadButton": { "enabled": true },
          "CharacterCounter": { "enabled": true },
          "GifPaste": { "enabled": true },
          "ImageFilename": { "enabled": true },
          "ImageZoom": { "enabled": true },
          "petpet": { "enabled": true },
          "ReverseImageSearch": { "enabled": true },
          "UserMessagesPronouns": { "enabled": true },
          "NoTrack": {
            "enabled": true,
            "disableAnalytics": true
          },
          "Settings": {
            "enabled": true,
            "settingsLocation": "aboveNitro",
            "includeVencordInfoWhenCopying": true
          }
        },
        "notifications": {
          "timeout": 5000,
          "position": "bottom-right",
          "useNative": "not-focused",
          "logLimit": 50
        }
      }
    '';
    force = true;
  };
 
  xdg.configFile."caelestia/hypr-vars.lua" = {
    text = ''
      return {
        fileExplorer = "nautilus",
      }
    '';
    force = true;
  }; 

  xdg.configFile."caelestia/hypr-user.lua" = {
    force = true;
    text = ''
      hl.monitor({
        output = "HDMI-A-1",
        mode = "2560x1440@144.00",
        position = "1920x0",
        scale = 1
      })

      hl.monitor({
        output = "eDP-2",
        mode = "1920x1200@144.00",
        position = "0x0",
        scale = 1
      })
    '';
  };

  # Keyboard layouts
  xdg.configFile."hypr/hyprland/input.lua" = {
    force = true;
    text = ''
      local vars = require("variables")

      hl.config({
        input = {
          kb_layout          = "us,se,ru",
          kb_options = "grp:alt_shift_toggle",
          numlock_by_default = false,
          repeat_delay       = 250,
          repeat_rate        = 35,
          focus_on_close     = 1,

          touchpad           = {
            natural_scroll       = true,
            disable_while_typing = vars.touchpadDisableTyping,
            scroll_factor        = vars.touchpadScrollFactor,
          },
        },

        binds = {
          scroll_event_delay = 0,
        },

        cursor = {
          hotspot_padding = 1,
        },
      })
    '';
  };

  # User-only packages
  home.packages = [
    inputs.caelestia-cli.packages.${pkgs.stdenv.hostPlatform.system}.with-shell
    pkgs.fuzzel
    pkgs.cliphist
    pkgs.wl-clipboard
    pkgs.grim
    pkgs.slurp
    pkgs.satty
    pkgs.swappy
    pkgs.gpu-screen-recorder
    pkgs.hyprpicker
    pkgs.vscodium
    pkgs.thunar
    pkgs.pavucontrol
    pkgs.todoist  
];

  # Program configurations
  programs.git = {
    enable = true;

    settings.user.name = "Sasha Romanova";
    settings.user.email = "fedor1378romanov@gmail.com";

    signing = {
      key = "~/.ssh/id_ed25519.pub";
      signByDefault = true;
      format = "ssh";
    };
  };

  programs.vim = {
    enable = true;
    plugins = with pkgs.vimPlugins; [
      # check pkgs.vimPlugins or use the zero-plugin function below.
    ]; # \p to trigger
    extraConfig = ''
      let g:mdip_imgdir = 'assets'
      
      function! PasteMarkdownImage()
        call mkdir('assets', 'p')
        let l:filename = 'assets/' . strftime('%Y-%m-%d-%H-%M-%S') . '.png'
        let l:cmd = 'wl-paste --type image/png > ' . shellescape(l:filename)
        call system(l:cmd)
        if getfsize(l:filename) > 0
          execute "normal! a![img](" . l:filename . ")\<Esc>F["
          startinsert
        else
          call delete(l:filename)
          echo "No PNG image found in clipboard."
        endif
      endfunction

      autocmd FileType markdown nnoremap <buffer> <leader>p :call PasteMarkdownImage()<CR>
    '';
  };

  imports = [
    inputs.spicetify-nix.homeManagerModules.default
  ];

  # ... your other options (home.packages, pointerCursor, etc.) ...

  programs.spicetify = {
    enable = true;

    enabledCustomApps = with spicePkgs.apps; [
      marketplace
    ];

    enabledExtensions = with spicePkgs.extensions; [
      adblockify
      shuffle
    ];

    theme = spicePkgs.themes.catppuccin;
    colorScheme = "mocha";
  };
 
  # Vis config
  # xdg.configFile."vis/visrc.lua".source = ./visrc.lua;
}
