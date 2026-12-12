local M = {}

local severity_colors = {
  ERROR = "DiagnosticError", WARN = "DiagnosticWarn",
  INFO = "DiagnosticInfo", HINT = "DiagnosticHint",
}

local function format_row(line, index)
  if line == "" then return {} end
  local label, value = vim.trim(line):match("^(.-)  +(.+)$")
  if index == 1 or (not label and line:sub(1, 1) ~= " ") then
    return { { "  " .. line, "Title" } }
  end
  if not label then
    return { { "  " .. line, line:match("^    ") and "Comment" or "Function" } }
  end
  local pad = math.max(2, 22 - vim.fn.strdisplaywidth(label))
  local status = { Enabled = "DiagnosticOk", Available = "DiagnosticOk", Unavailable = "DiagnosticWarn", Disabled = "DiagnosticWarn" }
  return {
    { "    " .. label, severity_colors[label] or "Identifier" },
    { string.rep(" ", pad) .. value, status[value] },
  }
end

function M.lines(buf)
  local name = vim.api.nvim_buf_get_name(buf)
  local lines = { name ~= "" and vim.fn.fnamemodify(name, ":~:.") or "[No name]",
    "Filetype  " .. (vim.bo[buf].filetype ~= "" and vim.bo[buf].filetype or "Unknown"), "", "Language servers" }
  local clients = vim.lsp.get_clients({ bufnr = buf })
  if #clients == 0 then lines[#lines + 1] = "  None attached" end
  for _, client in ipairs(clients) do
    local version = client.server_info and client.server_info.version
    lines[#lines + 1] = "  " .. client.name .. (version and (" " .. version) or "")
    lines[#lines + 1] = "    Root  " .. (client.root_dir or "Unknown")
    local capabilities = {}
    for _, capability in ipairs({
      { "workspace/diagnostic", "workspace diagnostics" },
      { "textDocument/formatting", "formatting" },
      { "textDocument/inlayHint", "inlay hints" },
      { "textDocument/codeAction", "code actions" },
      { "textDocument/rename", "rename" },
      { "textDocument/semanticTokens/full", "semantic tokens" },
    }) do
      if client:supports_method(capability[1], buf) then capabilities[#capabilities + 1] = capability[2] end
    end
    if #capabilities > 0 then lines[#lines + 1] = "    " .. table.concat(capabilities, ", ") end
    if client.name == "ruff" and not client:supports_method("workspace/diagnostic", buf) then
      local root = client.root_dir
      local available = root and root ~= "/" and root ~= vim.env.HOME and vim.fn.executable("ruff") == 1
      lines[#lines + 1] = "    CLI workspace scan  " .. (available and "Enabled on attach and save" or "Unavailable")
    end
  end

  local conform = require("conform")
  local formatters, fallback = conform.list_formatters_to_run(buf)
  vim.list_extend(lines, { "", "Formatting",
    "  On save  " .. ((vim.g.disable_autoformat or vim.b[buf].disable_autoformat) and "Disabled" or "Enabled"),
    "  Selected  " .. (#formatters > 0 and table.concat(vim.tbl_map(function(f) return f.name end, formatters), ", ") or "None"),
    "  LSP formatting selected  " .. (fallback and "Yes" or "No"),
  })
  for _, f in ipairs(conform.list_formatters(buf)) do
    lines[#lines + 1] = "  " .. f.name .. "  " .. (f.available and "Available" or "Unavailable")
  end

  vim.list_extend(lines, { "", "Diagnostics", "  Buffer display  " ..
    (vim.diagnostic.is_enabled({ bufnr = buf }) and "Enabled" or "Disabled") })
  for _, severity in ipairs({ "ERROR", "WARN", "INFO", "HINT" }) do
    local filter = { severity = vim.diagnostic.severity[severity] }
    lines[#lines + 1] = ("  %s  %d buffer / %d across editor"):format(severity,
      #vim.diagnostic.get(buf, filter), #vim.diagnostic.get(nil, filter))
  end
  local sources = {}
  for _, item in ipairs(vim.diagnostic.get(buf)) do
    if item.source then sources[item.source] = true end
  end
  local names = vim.tbl_keys(sources)
  table.sort(names)
  if #names > 0 then lines[#lines + 1] = "  Sources  " .. table.concat(names, ", ") end

  local ft = vim.bo[buf].filetype
  local dap = package.loaded.dap
  local session = dap and dap.session()
  vim.list_extend(lines, { "", "Testing and debugging",
    "  Debug session  " .. (session and "Active" or "Inactive") })
  if ft == "python" then
    local project = vim.fs.root(buf, ".venv")
    local venv = project and project .. "/.venv/bin/python"
    if not venv or vim.fn.executable(venv) ~= 1 then venv = vim.env.VIRTUAL_ENV and vim.env.VIRTUAL_ENV .. "/bin/python" end
    vim.list_extend(lines, { "  Configured  pytest and debugpy", "  Project interpreter  " .. (venv or "Adapter fallback") })
  elseif ft == "rust" then
    lines[#lines + 1] = "  Configured  Rustaceanvim tests and CodeLLDB"
  end
  local rows = {}
  for index, line in ipairs(lines) do
    rows[index] = format_row(line, index)
  end
  return rows
end

return M
