{ keymap, lib, ... }:
let
  inherit (keymap) nlua;
  discovery = action: "require('nickvim.discovery')." + action + "()";
in
{
  extraFiles."lua/nickvim/discovery".source = ./discovery;
  keymaps = [
    (nlua "<leader>?" (discovery "palette") "Search editor actions")
    (nlua "<leader>hh" (discovery "cheatsheet") "Browse shortcut cheat sheet")
    (nlua "<leader>hb" (discovery "buffer_keymaps") "Search buffer keymaps")
    (nlua "<leader>hk" "Snacks.picker.keymaps()" "Search all keymaps")
    (nlua "<leader>hc" "Snacks.picker.commands()" "Search commands")
    (nlua "<leader>ha" "Snacks.picker.autocmds()" "Search autocommands")
    (nlua "<leader>hp" (discovery "plugins") "Browse installed plugins")
    (nlua "<leader>hi" (discovery "inspect_buffer") "Inspect current buffer")
    (nlua "<leader>hl" "Snacks.picker.lsp_config()" "Inspect language servers")
    (nlua "<leader>hf" "vim.cmd.ConformInfo()" "Inspect formatters")
    (nlua "<leader>h?" "Snacks.picker.help()" "Search help pages")
  ];
  plugins.snacks.settings.dashboard = {
    enabled = true;
    sections = [
      {
        text = "Nickvim";
        padding = 1;
      }
      {
        key = "?";
        desc = "Search editor actions";
        action = lib.nixvim.mkRaw "function() ${discovery "palette"} end";
      }
      {
        section = "session";
        padding = 1;
      }
      {
        text = "Shortcuts to rediscover";
        padding = 1;
      }
      (lib.nixvim.mkRaw "function() return require('nickvim.discovery').random_tips(5) end")
    ];
  };
  plugins.which-key.settings.spec = [
    {
      __unkeyed-1 = "<leader>h";
      group = "Help and discovery";
    }
  ];
}
