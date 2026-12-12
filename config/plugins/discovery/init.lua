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

local function sheet(title, lines, on_enter)
  return Snacks.win({
    title = " " .. title .. " ", position = "float", width = 0.85, height = 0.8, text = lines,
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
  local lines, actions = { "/ Search · Enter runs normal-mode shortcuts · q Close" }, {}
  local category
  for _, item in ipairs(maps) do
    if category ~= item.category then
      category = item.category
      vim.list_extend(lines, { "", category })
    end
    lines[#lines + 1] = ("  [%s] %s  %s"):format(item.mode, item.key, item.name)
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
    return name .. "  [" .. packages[name] .. "]"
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
