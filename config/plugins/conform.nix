{ pkgs, lib, ... }:
{
  extraPackages = with pkgs; [
    jq
    just
    markdownlint-cli2
    prettierd
    shfmt
    stylua
    xmlstarlet
    yamlfmt
  ];
  files."ftplugin/bigfile.lua".extraConfigLua = "vim.b.disable_autoformat = true";

  plugins.conform-nvim = {
    enable = true;
    settings = {
      formatters_by_ft = {
        nix = [ "nixfmt" ];
        lua = [ "stylua" ];
        python = [
          "ruff_fix"
          "ruff_organize_imports"
          "ruff_format"
        ];
        javascript = [ "prettierd" ];
        javascriptreact = [ "prettierd" ];
        typescript = [ "prettierd" ];
        typescriptreact = [ "prettierd" ];
        just = [ "just" ];
        json = [ "jq" ];
        jsonc = [ "prettierd" ];
        markdown = [ "markdownlint-cli2" ];
        rust = [ "rustfmt" ];
        sh = [ "shfmt" ];
        xml = [ "xmlstarlet" ];
        yaml = [ "yamlfmt" ];
        "_" = [
          "squeeze_blanks"
          "trim_whitespace"
          "trim_newlines"
        ];
      };
      format_on_save = lib.nixvim.mkRaw ''
        function(bufnr)
          -- Disable with a global or buffer-local variable
          if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
            return
          end
          return { timeout_ms = 1500, lsp_format = "fallback" }
        end
      '';
    };
  };

  userCommands = {
    FormatDisable = {
      desc = "Disable autoformat-on-save";
      bang = true;
      command = lib.nixvim.mkRaw ''
        function(args)
          if args.bang then
            -- FormatDisable! will disable formatting just for this buffer
            vim.b.disable_autoformat = true
          else
            vim.g.disable_autoformat = true
          end
        end
      '';
    };
    FormatEnable = {
      desc = "Re-enable autoformat-on-save";
      command = lib.nixvim.mkRaw ''
        function(args)
          vim.b.disable_autoformat = false
          vim.g.disable_autoformat = false
        end
      '';
    };
  };
}
