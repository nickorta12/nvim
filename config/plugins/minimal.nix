{
  waylandSupport = false;

  globals.nvim_surround_no_mappings = true;

  plugins = {
    mini = {
      enable = true;
      modules = {
        ai = { };
      };
    };

    # Better surrounding of characters
    nvim-surround.enable = true;
  };
}
