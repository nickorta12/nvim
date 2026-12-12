local api = vim.api
local scans = {}

local function publish(client, namespace, issues)
  local files = {}
  for _, issue in ipairs(issues) do
    local buf = vim.fn.bufadd(issue.filename)
    if not client.attached_buffers[buf] and not vim.bo[buf].modified then
      files[buf] = files[buf] or {}
      table.insert(files[buf], {
        lnum = issue.location.row - 1,
        col = issue.location.column - 1,
        severity = vim.diagnostic.severity.WARN,
        source = "Ruff",
        code = issue.code,
        message = issue.message,
      })
    end
  end
  vim.diagnostic.reset(namespace)
  for buf, diagnostics in pairs(files) do
    vim.diagnostic.set(namespace, buf, diagnostics)
  end
end

local function scan(client)
  local root = client.root_dir
  if not root or root == "/" or root == vim.env.HOME then return end
  local namespace = api.nvim_create_namespace("ruff-workspace:" .. client.id)
  local previous = scans[client.id]
  if previous and previous.job then previous.job:kill(15) end
  local current = {}
  scans[client.id] = current
  vim.defer_fn(function()
    if scans[client.id] ~= current or client:is_stopped() then return end
    current.job = vim.system({ "ruff", "check", "--no-fix", "--output-format=json", "." },
      { cwd = root, text = true }, vim.schedule_wrap(function(result)
        current.job = nil
        if scans[client.id] ~= current or client:is_stopped() then return end
        if result.code > 1 or result.signal ~= 0 then
          vim.notify(result.stderr, vim.log.levels.WARN, { title = "Ruff workspace" })
          return
        end
        publish(client, namespace, vim.json.decode(result.stdout))
      end))
  end, 400)
end

api.nvim_create_autocmd({ "LspAttach", "LspDetach" }, {
  desc = "Manage Ruff workspace scans when the language server attaches or detaches",
  callback = function(event)
    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if not client or client.name ~= "ruff" or client:supports_method("workspace/diagnostic") then return end
    local namespace = api.nvim_create_namespace("ruff-workspace:" .. client.id)
    if event.event == "LspAttach" then
      -- The server owns live diagnostics for attached buffers.
      vim.diagnostic.reset(namespace, event.buf)
      scan(client)
    else
      vim.schedule(function()
        if next(client.attached_buffers) and not client:is_stopped() then
          scan(client)
        else
          scans[client.id] = nil
          vim.diagnostic.reset(namespace)
        end
      end)
    end
  end,
})

api.nvim_create_autocmd("BufWritePost", {
  desc = "Refresh Ruff workspace lint results after saving",
  pattern = { "*.py", "*.pyi", "*.ipynb", "pyproject.toml", "*ruff.toml" },
  callback = function(event)
    for _, client in ipairs(vim.lsp.get_clients({ name = "ruff" })) do
      if client.root_dir and vim.fs.relpath(client.root_dir, event.file)
        and not client:supports_method("workspace/diagnostic") then
        scan(client)
      end
    end
  end,
})
