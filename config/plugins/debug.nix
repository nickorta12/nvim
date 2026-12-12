{ pkgs, keymap, ... }:
let
  inherit (keymap) nlua;
  lldb = pkgs.vscode-extensions.vadimcn.vscode-lldb;
  adapter = "${lldb}/share/vscode/extensions/vadimcn.vscode-lldb/adapter/codelldb";
in
{
  extraPackages = [
    (pkgs.writeShellScriptBin "codelldb" ''
      exec "${adapter}" "$@"
    '')
  ];

  plugins = {
    dap.enable = true;
    dap-ui.enable = true;
    dap-virtual-text.enable = true;
    dap-python = {
      enable = true;
      testRunner = "\"pytest\"";
      resolvePython = ''
        function()
          local root = vim.fs.root(0, ".venv")
          if root and vim.fn.executable(root .. "/.venv/bin/python") == 1 then
            return root .. "/.venv/bin/python"
          end
          local python = vim.fn.exepath("python3")
          return python ~= "" and python or "${pkgs.python3}/bin/python3"
        end
      '';
    };
  };

  keymaps = [
    (nlua "<leader>db" "require('dap').toggle_breakpoint()" "Toggle breakpoint")
    (nlua "<leader>dc" "require('dap').continue()" "Debug or continue")
    (nlua "<leader>di" "require('dap').step_into()" "Step into")
    (nlua "<leader>do" "require('dap').step_over()" "Step over")
    (nlua "<leader>dO" "require('dap').step_out()" "Step out")
    (nlua "<leader>du" "require('dapui').toggle()" "Toggle debug UI")
    (nlua "<leader>de" "require('dapui').eval()" "Evaluate expression")
    (nlua "<leader>dq" "require('dap').terminate()" "Terminate debugging")
  ];
}
