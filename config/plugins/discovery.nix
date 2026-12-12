{ keymap, ... }:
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
    (nlua "<leader>hl" "vim.cmd.LspInfo()" "Inspect language servers")
    (nlua "<leader>hf" "vim.cmd.ConformInfo()" "Inspect formatters")
    (nlua "<leader>h?" "Snacks.picker.help()" "Search help pages")
  ];
  plugins.which-key.settings.spec = [
    {
      __unkeyed-1 = "<leader>h";
      group = "Help and discovery";
    }
  ];
}
