{ keymap, ... }:
let
  inherit (keymap)
    nmap
    xmap
    imap
    tmap
    nlua
    mkKeyLua
    ;

  diagnosticJump =
    key: count: severity: desc:
    nlua key ''
      vim.diagnostic.jump({ count = ${count}, severity = vim.diagnostic.severity.${severity} })
    '' desc;

  textobject =
    key: capture: desc:
    mkKeyLua [ "o" "x" ] key
      "require('nvim-treesitter-textobjects.select').select_textobject('@${capture}', 'textobjects')"
      desc;

  functionJump =
    key: direction: desc:
    nlua key
      "require('nvim-treesitter-textobjects.move').goto_${direction}_start('@function.outer', 'textobjects')"
      desc;

  # https://github.com/folke/snacks.nvim/issues/1628#issuecomment-2748889194
  # smartExplorer = /* lua */ ''
  #   if Snacks.picker.get({ source = "explorer" })[1] == nil then
  #     Snacks.picker.explorer()
  #   elseif Snacks.picker.get({ source = "explorer" })[1]:is_focused() == true then
  #     Snacks.picker.explorer()
  #   elseif Snacks.picker.get({ source = "explorer" })[1]:is_focused() == false then
  #     Snacks.picker.get({ source = "explorer" })[1]:focus()
  #   end
  # '';
in
{
  keymaps = [
    (nmap "<leader>or" "<cmd>OverseerRun<cr>" "Run project task")
    (nmap "<leader>ot" "<cmd>OverseerToggle<cr>" "Toggle task list")
    (nmap "<leader>oa" "<cmd>OverseerTaskAction<cr>" "Task actions")
    # nvim-surround keymaps
    (imap "<C-g>z" "<Plug>(nvim-surround-insert)"
      "Add a surrounding pair around the cursor (insert mode)"
    )
    (imap "<C-g>Z" "<Plug>(nvim-surround-insert-line)"
      "Add a surrounding pair around the cursor, on new lines (insert mode)"
    )
    (nmap "gz" "<Plug>(nvim-surround-normal)" "Add a surrounding pair around a motion (normal mode)")
    (nmap "gzz" "<Plug>(nvim-surround-normal-cur)"
      "Add a surrounding pair around the current line (normal mode)"
    )
    (nmap "gZ" "<Plug>(nvim-surround-normal-line)"
      "Add a surrounding pair around a motion, on new lines (normal mode)"
    )
    (nmap "gZZ" "<Plug>(nvim-surround-normal-cur-line)"
      "Add a surrounding pair around the current line, on new lines (normal mode)"
    )
    (xmap "Z" "<Plug>(nvim-surround-visual)" "Add a surrounding pair around a visual selection")
    (xmap "gZ" "<Plug>(nvim-surround-visual-line)"
      "Add a surrounding pair around a visual selection, on new lines"
    )
    (nmap "dz" "<Plug>(nvim-surround-delete)" "Delete a surrounding pair")
    (nmap "cz" "<Plug>(nvim-surround-change)" "Change a surrounding pair")
    (nmap "cZ" "<Plug>(nvim-surround-change-line)"
      "Change a surrounding pair, putting replacements on new lines"
    )

    # Buffer keymaps
    (nmap "<leader>bn" ":bn<cr>" "Next Buffer")
    (nmap "<leader>bp" ":bp<cr>" "Previous Buffer")
    (nmap "<A-,>" ":bn<cr>" "Next Buffer")
    (nmap "<A-.>" ":bp<cr>" "Previous Buffer")
    (nlua "<leader>bd" "Snacks.bufdelete()" "Close Buffer")
    (nlua "<leader>bw" "Snacks.bufdelete({ wipe = true })" "Wipe Buffer")
    (nlua "<leader>bD" "Snacks.bufdelete.other()" "Close Other Buffers")
    (nmap "<leader>bk" ":BufferLinePick<cr>" "Pick Buffer")
    (nmap "<leader>bK" ":BufferLinePickClose<cr>" "Pick Buffer Delete")

    (nmap "<leader>tn" ":tabn<cr>" "Next Tab")
    (nmap "<leader>tp" ":tabp<cr>" "Previous Tab")
    (nmap "<leader>t]" ":tabn<cr>" "Next Tab")
    (nmap "<leader>t[" ":tabp<cr>" "Previous Tab")
    (nmap "<leader>td" ":tabclose<cr>" "Close Tab")
    (nmap "<leader>tc" ":tabnew<cr>" "New Tab")
    (nmap "<leader>tt" ":wincmd T<cr>" "Open in tab")
    (nmap "<leader>tf" ":tabfirst<cr>" "First tab")
    (nmap "<leader>tl" ":tablast<cr>" "Last tab")

    (nmap "<C-d>" "<C-d>zz" "Scroll Down")
    (nmap "<C-u>" "<C-u>zz" "Scroll Up")

    (nmap "<leader>y" ":Yazi<cr>" "Open File Browser (Yazi)")

    (nlua "<c-g>" /* lua */ "Snacks.lazygit()" "Open LazyGit")

    (nmap "<c-h>" "<c-w>h" "Go to Left Window")
    (nmap "<c-j>" "<c-w>j" "Go to Lower Window")
    (nmap "<c-k>" "<c-w>k" "Go to Upper Window")
    (nmap "<c-l>" "<c-w>l" "Go to Right Window")
    (nlua "<Esc>" /* lua */ ''
      local ns = vim.api.nvim_create_namespace("nvim.multicursor")
      vim.api.nvim_buf_clear_namespace(0, ns, 0, -1)
    '' "Clear multicursors")

    # Mini.ai uses an and in for the next text object.
    (mkKeyLua "x" "<leader>v" "vim.treesitter.select('parent', vim.v.count1)" "Expand syntax selection")
    (mkKeyLua "x" "<leader>V" "vim.treesitter.select('child', vim.v.count1)" "Shrink syntax selection")

    (textobject "af" "function.outer" "Around function")
    (textobject "if" "function.inner" "Inside function")
    (textobject "ac" "class.outer" "Around class")
    (textobject "ic" "class.inner" "Inside class")
    (textobject "aa" "parameter.outer" "Around argument")
    (textobject "ia" "parameter.inner" "Inside argument")
    (textobject "ai" "conditional.outer" "Around conditional")
    (textobject "ii" "conditional.inner" "Inside conditional")
    (functionJump "]f" "next" "Next function")
    (functionJump "[f" "previous" "Previous function")

    (diagnosticJump "]e" "vim.v.count1" "ERROR" "Next error")
    (diagnosticJump "[e" "-vim.v.count1" "ERROR" "Previous error")
    (diagnosticJump "]w" "vim.v.count1" "WARN" "Next warning")
    (diagnosticJump "[w" "-vim.v.count1" "WARN" "Previous warning")
    (nlua "]r" "Snacks.words.jump(vim.v.count1, true)" "Next highlighted reference")
    (nlua "[r" "Snacks.words.jump(-vim.v.count1, true)" "Previous highlighted reference")
    (nlua "<leader>cd" "vim.diagnostic.open_float({ scope = 'line' })" "Line diagnostics")
    (nlua "<leader>cl" ''
      local lens = vim.lsp.codelens
      local filter = { bufnr = 0 }
      lens.enable(not lens.is_enabled(filter), filter)
    '' "Toggle buffer CodeLens")

    (nmap "<leader>xt" "<cmd>TodoTrouble<cr>" "Project TODOs")
    (nmap "<leader>xx" ":Trouble diagnostics toggle<cr>" "Diagnostics")
    (nmap "<leader>xX" ":Trouble diagnostics toggle filter.buf=0<cr>" "Buffer Diagnostics")
    (nmap "<leader>xs" ":Trouble symbols toggle focus=false<cr>" "Symbols")
    (nmap "<leader>xl" ":Trouble lsp toggle focus=false win.position=right<cr>"
      "LSP Definitions / References"
    )
    (nmap "<leader>xL" ":Trouble loclist toggle<cr>" "Location List")
    (nmap "<leader>xQ" ":Trouble qflist toggle<cr>" "Quickfix List")

    (nlua "<leader>F" /* lua */ "require('conform').format()" "Format buffer")

    (nmap "<leader>um" "<cmd>RenderMarkdown toggle<cr>" "Toggle Markdown rendering")
    (nmap "<leader>rr" "<cmd>GrugFar<cr>" "Replace across project")
    (nmap "<leader>rw" "yiw:s/<c-r>\"/" "Replace word in line")
    (nmap "<leader>rW" "yiw:%s/<c-r>\"/" "Replace word in file")

    (nmap "<leader>;" "mmA;<esc>`m" "Add semicolon")
    (imap "<c-g>;" "<esc>mmA;<esc>`ma" "Add semicolon")
    # Used by buffers which i like better
    # (nmap "<leader>," "mmA,<esc>`m" "Add comma")
    (imap "<C-g>," "<esc>mmA,<esc>`ma" "Add comma")

    # Snacks pickers
    # Top Pickers & Explorer
    (nlua "<leader><space>" /* lua */ "Snacks.picker.smart()" "Smart Find Files")
    (nlua "<leader>," /* lua */ "Snacks.picker.buffers({focus='list'})" "Buffers")
    (nlua "<leader>/" /* lua */ "Snacks.picker.grep()" "Grep")
    (nlua "<leader>:" /* lua */ "Snacks.picker.command_history()" "Command History")
    (nlua "<leader>n" /* lua */ "Snacks.picker.notifications()" "Notification History")
    # (nlua "<leader>e" smartExplorer "File Explorer")
    # (nlua "\\" smartExplorer "File Explorer")
    (nmap "<leader>e" ":Neotree<CR>" "File Explorer")
    (nmap "\\" ":Neotree toggle<CR>" "File Explorer")
    # -- Find
    (nlua "<leader>fb" /* lua */ "Snacks.picker.buffers({focus='list'})" "Buffers")
    (nlua "<leader>ff" /* lua */ "Snacks.picker.files()" "Find Files")
    (nlua "<leader>fg" /* lua */ "Snacks.picker.git_files()" "Find Git Files")
    (nlua "<leader>fp" /* lua */ "Snacks.picker.projects()" "Projects")
    (nlua "<leader>fr" /* lua */ "Snacks.picker.recent()" "Recent")
    # -- Git
    (nlua "<leader>gg" /* lua */ "Snacks.lazygit()" "Open LazyGit")
    (nlua "<leader>gb" /* lua */ "Snacks.picker.git_branches({focus='list'})" "Git Branches")
    (nlua "<leader>gl" /* lua */ "Snacks.picker.git_log({focus='list'})" "Git Log")
    (nlua "<leader>gL" /* lua */ "Snacks.picker.git_log_line({focus='list'})" "Git Log Line")
    (nlua "<leader>gs" /* lua */ "Snacks.picker.git_status({focus='list'})" "Git Status")
    (nlua "<leader>gS" /* lua */ "Snacks.picker.git_stash({focus='list'})" "Git Stash")
    (nlua "<leader>gd" /* lua */ "Snacks.picker.git_diff({focus='list'})" "Git Diff (Hunks)")
    (nlua "<leader>gf" /* lua */ "Snacks.picker.git_log_file({focus='list'})" "Git Log File")
    (nmap "<leader>gD" ":DiffviewOpen<cr>" "Open Diffview")
    (nmap "<leader>gq" ":DiffviewClose<cr>" "Close Diffview")
    (nmap "<leader>gF" ":DiffviewFileHistory %<cr>" "Git File History")
    (nmap "<leader>gH" ":DiffviewFileHistory<cr>" "Git Repo History")
    (nlua "]h" /* lua */ "require('gitsigns').nav_hunk('next')" "Next Git Hunk")
    (nlua "[h" /* lua */ "require('gitsigns').nav_hunk('prev')" "Previous Git Hunk")
    (nlua "<leader>ghs" /* lua */ "require('gitsigns').stage_hunk()" "Stage Git Hunk")
    (nlua "<leader>ghr" /* lua */ "require('gitsigns').reset_hunk()" "Reset Git Hunk")
    (xmap "<leader>ghs" ":Gitsigns stage_hunk<cr>" "Stage selected lines")
    (xmap "<leader>ghr" ":Gitsigns reset_hunk<cr>" "Reset selected lines")
    (nlua "<leader>ghu" "require('gitsigns').undo_stage_hunk()" "Undo last hunk stage")
    (nlua "<leader>ugb" "require('gitsigns').toggle_current_line_blame()" "Toggle inline Git blame")
    (mkKeyLua [ "o" "x" ] "ih" "require('gitsigns').select_hunk()" "Git hunk")
    (nlua "<leader>ghp" /* lua */ "require('gitsigns').preview_hunk()" "Preview Git Hunk")
    (nlua "<leader>ghb" /* lua */ "require('gitsigns').blame_line({ full = true })" "Blame Git Line")
    (nlua "<leader>ghd" /* lua */ "require('gitsigns').diffthis()" "Diff Git File")
    (nlua "<leader>ghS" /* lua */ "require('gitsigns').stage_buffer()" "Stage Git Buffer")
    (nlua "<leader>ghR" /* lua */ "require('gitsigns').reset_buffer()" "Reset Git Buffer")
    (nlua "<leader>sg" /* lua */ "Snacks.picker.grep()" "Grep")
    # -- Search
    (nlua "<leader>sa" /* lua */ "Snacks.picker.autocmds()" "Autocmds")
    (nlua "<leader>sb" /* lua */ "Snacks.picker.lines()" "Buffer Lines")
    (nlua "<leader>sB" /* lua */ "Snacks.picker.grep_buffers()" "Grep Open Buffers")
    (nlua "<leader>sc" /* lua */ "Snacks.picker.command_history()" "Command History")
    (nlua "<leader>sC" /* lua */ "Snacks.picker.commands()" "Commands")
    (nlua "<leader>sd" /* lua */ "Snacks.picker.diagnostics()" "Diagnostics")
    (nlua "<leader>sD" /* lua */ "Snacks.picker.diagnostics_buffer()" "Buffer Diagnostics")
    (nlua "<leader>sh" /* lua */ "Snacks.picker.help()" "Help Pages")
    (nlua "<leader>sH" /* lua */ "Snacks.picker.highlights()" "Highlights")
    (nlua "<leader>si" /* lua */ "Snacks.picker.icons()" "Icons")
    (nlua "<leader>sj" /* lua */ "Snacks.picker.jumps({layout='vertical'})" "Jumps")
    (nlua "<leader>sk" /* lua */ "Snacks.picker.keymaps({layout={preset='vertical', preview=false}})" "Keymaps")
    (nlua "<leader>sl" /* lua */ "Snacks.picker.loclist()" "Location List")
    (nlua "<leader>sm" /* lua */ "Snacks.picker.marks()" "Marks")
    (nlua "<leader>sq" /* lua */ "Snacks.picker.qflist()" "Quickfix List")
    (nlua "<leader>sR" /* lua */ "Snacks.picker.resume()" "Resume")
    (nlua "<leader>su" /* lua */ "Snacks.picker.undo({focus='list', layout='vertical'})" "Undo History")
    (nlua "<leader>ft" /* lua */ "Snacks.terminal()" "Terminal")
    (mkKeyLua [ "n" "t" ] "<c-/>" /* lua */ "Snacks.terminal()" "Terminal")

    # Flash keybindings
    # https://github.com/folke/flash.nvim?tab=readme-ov-file#-installation
    (mkKeyLua [ "n" "x" "o" ] "s" /* lua */ "require('flash').jump()" "Flash")
    (mkKeyLua [ "n" "x" "o" ] "S" /* lua */ "require('flash').treesitter()" "Flash Treesitter")
    (mkKeyLua [ "o" ] "r" /* lua */ "require('flash').remote()" "Remote Flash")
    (mkKeyLua [ "o" "x" ] "R" /* lua */ "require('flash').treesitter_search()" "Treesitter Search")
    (mkKeyLua [ "c" ] "<c-s>" /* lua */ "require('flash').toggle()" "Toggle Flash Search")

    (tmap "<C-x>" "<C-\\><C-n>" "Leave terminal input mode")
  ];
  plugins = {
    which-key = {
      enable = true;
      settings = {
        spec = [
          {
            __unkeyed-1 = "<leader>o";
            group = "Tasks";
          }
          {
            __unkeyed-1 = "<leader>T";
            group = "Tests";
          }
          {
            __unkeyed-1 = "<leader>d";
            group = "Debug";
          }
          {
            __unkeyed-1 = "<leader>b";
            group = "Buffers";
          }
          {
            __unkeyed-1 = "<leader>f";
            group = "Find/File";
          }
          {
            __unkeyed-1 = "<leader>s";
            group = "Search";
          }
          {
            __unkeyed-1 = "<leader>g";
            group = "Git";
          }
          {
            __unkeyed-1 = "<leader>gh";
            group = "Git Hunks";
          }
          {
            __unkeyed-1 = "<leader>t";
            group = "Tab";
          }
          {
            __unkeyed-1 = "<leader>r";
            group = "Replace";
          }
          {
            __unkeyed-1 = "<leader>x";
            group = "Diagnostics";
          }
          {
            __unkeyed-1 = "<leader>c";
            group = "Code";
          }
          {
            __unkeyed-1 = "<leader>u";
            group = "UI/Toggle";
          }
        ];
      };
    };
  };
}
