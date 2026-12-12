{ pkgs, ... }:
let
  inherit (pkgs.vimPlugins) neotest-python neotest;
  onCommand = cmd: {
    enable = true;
    settings = { inherit cmd; };
  };
in
{
  plugins = {
    lz-n.enable = true;
    # The adapter would otherwise put a second copy of Neotest in pack/start.
    neotest.adapters.python.package = neotest-python // {
      dependencies = builtins.filter (dep: dep != neotest) neotest-python.dependencies;
    };
    neotest.lazyLoad = onCommand [ "Neotest" ];
    grug-far.lazyLoad = onCommand [ "GrugFar" ];
    overseer.lazyLoad = onCommand [
      "OverseerRun"
      "OverseerToggle"
      "OverseerTaskAction"
      "OverseerOpen"
      "OverseerShell"
    ];
    diffview.lazyLoad = onCommand [
      "DiffviewOpen"
      "DiffviewFileHistory"
      "DiffviewClose"
      "DiffviewToggleFiles"
      "DiffviewFocusFiles"
      "DiffviewRefresh"
    ];
    render-markdown.lazyLoad = {
      enable = true;
      settings = {
        ft = "markdown";
        cmd = "RenderMarkdown";
      };
    };
    dap-ui.lazyLoad = {
      enable = true;
      settings.keys = [
        {
          __unkeyed-1 = "<leader>du";
          __unkeyed-2 = "<cmd>lua require('dapui').toggle()<cr>";
          desc = "Toggle debug UI";
        }
        {
          __unkeyed-1 = "<leader>de";
          __unkeyed-2 = "<cmd>lua require('dapui').eval()<cr>";
          desc = "Evaluate expression";
        }
      ];
    };
  };
}
