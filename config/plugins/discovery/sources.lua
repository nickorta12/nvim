local M = {}
local api = vim.api

function M.mappings(buf, local_only)
  local items = {}
  local leader = vim.g.mapleader or "\\"
  local label = leader == " " and "Space " or (leader .. " ")
  local groups = {}
  for _, spec in ipairs(require("which-key.config").options.spec or {}) do
    if spec.group and type(spec[1]) == "string" then
      groups[spec[1]:gsub("^<leader>", function() return label end)] = spec.group
    end
  end

  for _, mode in ipairs({ "n", "i", "x", "s", "o", "t", "c" }) do
    local seen = {}
    local function add(maps, scope)
      for _, map in ipairs(maps) do
        if not seen[map.lhs] and not map.lhs:match("^<Plug>") and not map.lhs:match("^<SNR>") then
          seen[map.lhs] = true
          local key = map.lhs
          local normalized = key:gsub("^<Space>", " ")
          if normalized:sub(1, #leader) == leader then
            key = label .. normalized:sub(#leader + 1)
          end
          local category, longest = "Other mappings", 0
          for prefix, group in pairs(groups) do
            if #prefix > longest and key:sub(1, #prefix) == prefix then
              category, longest = group, #prefix
            end
          end
          local name = map.desc or (map.rhs ~= "" and map.rhs) or key
          local info = map.callback and type(map.callback) == "function" and debug.getinfo(map.callback, "S")
          local source = info and info.source:match("^@(.+)$")
          items[#items + 1] = {
            text = table.concat({ name, key, category, mode, scope, map.rhs or "", source or "" }, " "),
            name = name, key = key, lhs = map.lhs, mode = mode, category = category,
            described = map.desc ~= nil, kind = "mapping",
            preview = { text = table.concat({
              name, "", "Shortcut  " .. key, "Mode      " .. mode, "Scope     " .. scope,
              source and ("Source    " .. source .. ":" .. info.linedefined) or "",
            }, "\n") },
          }
        end
      end
    end
    add(api.nvim_buf_get_keymap(buf, mode), "Buffer")
    if not local_only then add(api.nvim_get_keymap(mode), "Global") end
  end
  return items
end

function M.items(buf)
  local items = M.mappings(buf)
  local command_source = require("snacks.picker.source.vim").commands()
  command_source(function(item)
    item.kind, item.name, item.key, item.category = "command", item.desc or item.cmd, ":" .. item.cmd, "Commands"
    item.text = table.concat({ item.key, item.name, item.command.definition or "" }, " ")
    items[#items + 1] = item
  end)
  for _, ac in ipairs(api.nvim_get_autocmds({})) do
    local name = ac.desc or ac.group_name or ac.event
    local details = table.concat({ ac.event, ac.pattern or "", ac.command or "" }, " ")
    items[#items + 1] = {
      kind = "autocmd", name = name, key = ac.event, category = "Autocommands",
      text = name .. " " .. details, preview = { text = name .. "\n\n" .. details },
    }
  end
  return items
end

return M
