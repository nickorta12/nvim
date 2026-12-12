local M = {}
local api = vim.api

local function sources()
  return require("nickvim.discovery.sources")
end

local function execute(item, win)
  if not api.nvim_win_is_valid(win) then return end
  api.nvim_set_current_win(win)
  if item.kind == "mapping" and item.mode == "n" then
    api.nvim_feedkeys(api.nvim_replace_termcodes(item.lhs, true, false, true), "mt", false)
  elseif item.kind == "command" then
    if item.command.nargs == "0" then
      vim.cmd[item.cmd]()
      return
    end
    local suffix = item.command.nargs and item.command.nargs ~= "0" and " " or ""
    api.nvim_feedkeys(":" .. item.cmd .. suffix, "n", false)
  end
end

local function pick(title, items)
  local win = api.nvim_get_current_win()
  Snacks.picker.pick({
    title = title,
    items = items,
    format = function(item)
      return { { item.category .. "  ", "Comment" }, { item.name }, { "  " .. item.key, "Special" } }
    end,
    preview = "preview",
    win = { input = { keys = {
      ["<C-y>"] = { function(_, item)
        if item then vim.fn.setreg('"', item.kind == "mapping" and item.lhs or item.key) end
      end, mode = { "n", "i" } },
      ["<C-p>"] = { "toggle_preview", mode = { "n", "i" } },
    } } },
    confirm = function(picker, item)
      if not item then return end
      if item.kind == "command" or (item.kind == "mapping" and item.mode == "n") then
        picker:close()
        vim.schedule(function() execute(item, win) end)
      end
    end,
  })
end

function M.palette()
  pick("Editor actions · Enter to act · Ctrl-Y to yank", sources().items(api.nvim_get_current_buf()))
end

function M.buffer_keymaps()
  pick("Buffer shortcuts", sources().mappings(api.nvim_get_current_buf(), true))
end

local highlights = api.nvim_create_namespace("nickvim.discovery")

local function sheet(title, rows, on_enter)
  local lines = {}
  for i, row in ipairs(rows) do
    local parts = {}
    for _, chunk in ipairs(row) do
      parts[#parts + 1] = chunk[1]
    end
    lines[i] = table.concat(parts)
  end
  return Snacks.win({
    title = " " .. title .. " ", title_pos = "center", border = "rounded",
    position = "float", width = 0.85, height = 0.8, text = lines,
    wo = { cursorline = true, wrap = true, linebreak = true, breakindent = true },
    on_buf = function(view)
      for i, row in ipairs(rows) do
        local col = 0
        for _, chunk in ipairs(row) do
          local finish = col + #chunk[1]
          if chunk[2] and finish > col then
            api.nvim_buf_set_extmark(view.buf, highlights, i - 1, col, {
              end_col = finish, hl_group = chunk[2],
            })
          end
          col = finish
        end
      end
    end,
    enter = true, bo = { modifiable = false, filetype = "nickvim-discovery" },
    keys = {
      q = "close", ["<Esc>"] = "close",
      ["<CR>"] = function(self)
        if on_enter then on_enter(self) end
      end,
    },
  })
end

function M.cheatsheet()
  local win = api.nvim_get_current_win()
  local maps = vim.tbl_filter(function(item) return item.described end, sources().mappings(api.nvim_get_current_buf()))
  table.sort(maps, function(a, b)
    if a.category == b.category then return a.key < b.key end
    return a.category < b.category
  end)
  local lines, actions = { {
    { "  /", "Special" }, { " Search    " }, { "Enter", "Special" },
    { " Run normal-mode shortcut    " }, { "q", "Special" }, { " Close" },
  } }, {}
  local category
  for _, item in ipairs(maps) do
    if category ~= item.category then
      category = item.category
      vim.list_extend(lines, { {}, { { "  " .. category, "Title" } } })
    end
    local pad = math.max(2, 16 - vim.fn.strdisplaywidth(item.key))
    lines[#lines + 1] = {
      { "  [" .. item.mode .. "]  ", "Comment" }, { item.key, "Special" },
      { string.rep(" ", pad) .. item.name },
    }
    actions[#lines] = item
  end
  sheet("Shortcut cheat sheet", lines, function(view)
    local item = actions[api.nvim_win_get_cursor(view.win)[1]]
    if item and item.mode == "n" then
      view:close()
      vim.schedule(function() execute(item, win) end)
    end
  end)
end

function M.inspect_buffer()
  sheet("Buffer inspector", require("nickvim.discovery.inspect").lines(api.nvim_get_current_buf()))
end

function M.plugins()
  local packages = {}
  for _, path in ipairs(vim.opt.packpath:get()) do
    for _, dir in ipairs(vim.fn.globpath(path, "pack/*/*/*", false, true)) do
      local name = vim.fs.basename(dir)
      packages[name] = vim.fs.basename(vim.fs.dirname(dir)) == "opt" and "optional" or "startup"
    end
  end
  local names = vim.tbl_keys(packages)
  table.sort(names)
  sheet("Installed packages", vim.tbl_map(function(name)
    local kind = packages[name]
    return { { "  " .. kind .. "  ", kind == "startup" and "Function" or "Type" }, { name } }
  end, names))
end

function M.random_tips(count)
  local maps = vim.tbl_filter(function(item)
    return item.mode == "n" and item.described and item.key:match("^Space ")
      and item.category ~= "Help and discovery"
  end, sources().mappings(api.nvim_get_current_buf()))
  local tips = {}
  while #maps > 0 and #tips < count do
    local item = table.remove(maps, math.random(#maps))
    tips[#tips + 1] = { text = { { item.key .. "  ", hl = "Special" }, { item.name } } }
  end
  return tips
end

return M
