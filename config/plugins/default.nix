{ lib, pkgs, ... }:
{
  imports = [
    ./conform.nix
    ./debug.nix
    ./discovery.nix
    ./git.nix
    ./lsp.nix
    ./lazy.nix
    ./minimal.nix
    ./testing.nix
    ./treesitter.nix
  ];

  # extraConfigLuaPre = ''
  #   if vim.env.PROF then
  #       require("snacks.profiler").startup({
  #         startup = {
  #           event = "VimEnter", -- stop profiler on this event. Defaults to `VimEnter`
  #           -- event = "UIEnter",
  #           -- event = "VeryLazy",
  #         },
  #       })
  #     end
  # '';

  plugins = {
    render-markdown = {
      enable = true;
      settings = {
        code.style = "normal";
        sign.enabled = false;
        ignore.__raw = ''
          function(buf)
            for _, win in ipairs(vim.fn.win_findbuf(buf)) do
              local source = vim.w[win]["textDocument/hover"]
              if source and vim.bo[source].filetype == "python" then
                return true
              end
            end
            return false
          end
        '';
      };
    };
    grug-far.enable = true;
    overseer.enable = true;
    todo-comments.enable = true;
    treesitter-textobjects.enable = true;
    lastplace.enable = true;
    # Auto make pairs
    nvim-autopairs.enable = true;
    # Nicer tab line
    bufferline = {
      enable = true;
      settings.options = {
        mode = "tabs";
        diagnostics = "nvim_lsp";
        separator_style = "slant";
        show_duplicate_prefix = false;
        custom_filter = lib.nixvim.mkRaw ''
          function(buf_number, buf_numbers)
            return vim.bo[buf_number].filetype ~= "snacks_picker_input"
          end
        '';
      };
    };
    # Like harpoon to save files
    # arrow = {
    #   enable = true;
    #   settings = {
    #     show_icons = true;
    #     leader_key = ";";
    #     buffer_leader_key = "m";
    #   };
    # };
    # Better status line
    lualine = {
      enable = true;
      settings.sections.lualine_x = [
        "diagnostics"
        "encoding"
        "fileformat"
        "filetype"
      ];
    };
    # Indent guides
    indent-blankline.enable = true;
    # Better file finder
    yazi = {
      enable = true;
      settings = {
        enable_mouse_support = true;
      };
    };
    # Sidebar
    neo-tree = {
      enable = true;
      settings = {
        close_if_last_window = true;
        filesystem = {
          use_libuv_file_watcher = true;
          follow_current_file.enabled = true;
        };
        window.mappings = {
          "<cr>" = "open_with_window_picker";
          "l" = "open";
          "h" = "close_node";
        };
      };
    };

    # Better vim motions
    flash = {
      enable = true;
      settings = {
        modes.char.enabled = false;
      };
    };

    # Transparent background
    transparent = {
      enable = true;
      autoLoad = true;
    };

    web-devicons.enable = true;

    # Session management
    auto-session = {
      enable = true;
      settings = {
        pre_save_cmds = [
          "silent! Neotree close"
        ];
        post_restore_cmds = [
          "silent! Neotree close"
        ];
      };
    };

    snacks = {
      enable = true;
      settings = {
        bigfile.enabled = true;
        words.enabled = true;
        input.enabled = true;
        lazygit.enabled = true;
        notifier.enabled = true;
        # profiler.enabled = true;
        terminal.enabled = true;
        picker = {
          enabled = true;
          db.sqlite3_path = "${pkgs.sqlite.out}/lib/libsqlite3${pkgs.stdenv.hostPlatform.extensions.sharedLibrary}";
        };
        explorer.enabled = false;
      };
      luaConfig.post = ''
        Snacks.toggle.option("wrap", {name = "Wrap"}):map("<leader>uw")
        Snacks.toggle.diagnostics():map("<leader>ud")
        Snacks.toggle.inlay_hints():map("<leader>uh")
        Snacks.layout.no_preview = {
          
        }
      '';
    };
  };

  extraPackages = [ pkgs.ripgrep ];
  extraPlugins = with pkgs.vimPlugins; [
    nvim-window-picker
    tiny-cmdline-nvim
  ];
  opts.cmdheight = 0;
  extraConfigLua = ''
    require("vim._core.ui2").enable({})
    local cmdline = require("tiny-cmdline")
    cmdline.setup({ on_reposition = cmdline.adapters.blink })

    require("window-picker").setup({
      hint = "floating-big-letter"
    })
  '';

  dependencies = {
    # Explicitly disabled to reduce closure size. Everywhere I use this has git already
    git.enable = false;
    yazi.package = pkgs.yazi.override { optionalDeps = [ ]; };
  };
}
