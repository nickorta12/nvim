{ keymap, pkgs, ... }:
let
  inherit (keymap) nmap;
  python = pkgs.python3.withPackages (ps: [ ps.pytest ]);
in
{
  plugins.neotest = {
    enable = true;
    adapters.python = {
      enable = true;
      settings = {
        runner = "pytest";
        python.__raw = ''
          function(root)
            local project = vim.fs.root(root or 0, ".venv")
            if project and vim.fn.executable(project .. "/.venv/bin/python") == 1 then
              return project .. "/.venv/bin/python"
            end
            if vim.env.VIRTUAL_ENV then
              return vim.env.VIRTUAL_ENV .. "/bin/python"
            end
            return "${python}/bin/python"
          end
        '';
      };
    };
    settings.adapters = [ "require('rustaceanvim.neotest')" ];
  };

  keymaps = [
    (nmap "<leader>Tn" "<cmd>Neotest run<cr>" "Test nearest")
    (nmap "<leader>Tf" "<cmd>Neotest run file<cr>" "Test file")
    (nmap "<leader>Ta" "<cmd>Neotest run vim.fn.getcwd()<cr>" "Test suite")
    (nmap "<leader>Tl" "<cmd>Neotest run last<cr>" "Repeat test")
    (nmap "<leader>Td" "<cmd>Neotest run strategy=dap<cr>" "Debug nearest test")
    (nmap "<leader>Ts" "<cmd>Neotest summary toggle<cr>" "Toggle test summary")
    (nmap "<leader>To" "<cmd>Neotest output<cr>" "Show test output")
    (nmap "<leader>Tx" "<cmd>Neotest stop<cr>" "Stop test")
  ];
}
