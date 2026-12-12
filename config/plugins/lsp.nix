{
  pkgs,
  keymap,
  lib,
  ...
}:
let
  inherit (keymap) nlua;
  inherit (lib.nixvim.lua) toLuaObject;
in
{
  plugins = {
    glance.enable = true;
    lsp = {
      enable = true;
      servers = {
        # nil_ls = {
        #   enable = true;
        #   settings.nix = {
        #     maxMemoryMB = lib.mkDefault 4096;
        #     flake.autoEvalInputs = true;
        #   };
        #   onAttach.function = "client.server_capabilities.semanticTokensProvider = nil";
        # };
        blueprint_ls.enable = true;
        nixd = {
          enable = true;
          settings.formatting.command = [ "nixfmt" ];
          onAttach.function = "client.server_capabilities.semanticTokensProvider = nil";
        };
        pyrefly = {
          enable = true;
          package = pkgs.pyrefly;
          extraOptions = {
            on_init = lib.nixvim.mkRaw ''
              function(client)
                local caps = client.server_capabilities
                client.server_capabilities = {
                  textDocumentSync = caps.textDocumentSync,
                  hoverProvider = caps.hoverProvider,
                  positionEncoding = caps.positionEncoding,
                }
              end
            '';
            handlers = {
              "textDocument/publishDiagnostics" = lib.nixvim.mkRaw "function() end";
              "client/registerCapability" = lib.nixvim.mkRaw "function() return vim.NIL end";
            };
          };
        };
        ty = {
          enable = true;
          onAttach.function = "client.server_capabilities.hoverProvider = nil";
          package = pkgs.callPackage ./ty.nix { };
          settings.ty.diagnosticMode = "workspace";
        };
        vtsls = {
          enable = true;
          rootMarkers = [
            "tsconfig.json"
            "jsconfig.json"
            "package.json"
            "metadata.json"
            ".git"
          ];
          settings.typescript.tsserver.experimental.enableProjectDiagnostics = true;
          extraOptions.handlers."textDocument/publishDiagnostics" = lib.nixvim.mkRaw ''
            function(err, result, ctx, config)
              local client = vim.lsp.get_client_by_id(ctx.client_id)
              if result and result.uri:match("^file:///nix/store/") and client
                and not (client.root_dir or ""):match("^/nix/store/") then
                return
              end
              return vim.lsp.handlers[ctx.method](err, result, ctx, config)
            end
          '';
          settings."js/ts".implicitProjectConfig = {
            checkJs = true;
            strictNullChecks = true;
          };
        };
        ruff = {
          enable = true;
          onAttach.function = "client.server_capabilities.hoverProvider = nil";
        };
        jsonls = {
          enable = true;
          settings.json = {
            schemas = lib.nixvim.mkRaw ''
              {
                {
                  fileMatch = {
                    vim.fn.stdpath("config") .. "/neoconf.json",
                    ".neoconf.json",
                  },
                  schema = require("neoconf.schema").get():get(),
                },
              }
            '';
            validate.enable = true;
          };
        };
        lua_ls.enable = true;
      };
      keymaps.extra =
        let
          rightbar = toLuaObject {
            layout = {
              preset = "right";
              preview = false;
            };
            jump.close = false;
            auto_close = false;
            focus = "list";
          };
        in
        [
          (nlua "K" /* lua */ "vim.lsp.buf.hover()" "Hover")
          (nlua "gS" /* lua */ "vim.lsp.buf.signature_help()" "Show signature help")

          # LSP navigation
          (nlua "go" /* lua */ "Snacks.picker.lsp_type_definitions()" "Goto Type Definition")
          (nlua "gd" /* lua */ "Snacks.picker.lsp_definitions()" "Goto Definition")
          (nlua "gD" /* lua */ "vim.cmd.Glance('definitions')" "Peek Definition")
          (nlua "gO" /* lua */ "vim.cmd.Glance('type_definitions')" "Peek Type Definition")
          (nlua "grd" /* lua */ "Snacks.picker.lsp_declarations()" "Goto Declaration")
          (nlua "grr" /* lua */ "Snacks.picker.lsp_references(${rightbar})" "Goto References")
          (nlua "gri" /* lua */ "Snacks.picker.lsp_implementations()" "Goto Implementation")
          (nlua "grt" /* lua */ "Snacks.picker.lsp_type_definitions()" "Goto Type Definition")
          (nlua "<leader>ss" /* lua */ "Snacks.picker.lsp_symbols(${rightbar})" "LSP Symbols")
          (nlua "<leader>sS" /* lua */ "Snacks.picker.lsp_workspace_symbols(${rightbar})" "LSP Workspace Symbols")
          (nlua "<F2>" /* lua */ "vim.lsp.buf.rename()" "Rename")
          (nlua "<F4>" /* lua */ "vim.lsp.buf.code_action()" "Code action")

          # Code actions
          (nlua "<leader>ca" /* lua */ "vim.lsp.buf.code_action()" "Code action")
          (nlua "<leader>cr" /* lua */ "vim.lsp.buf.rename()" "Rename")
          (nlua "<leader>cs" /* lua */ "vim.lsp.buf.signature_help()" "Show signature help")
          (nlua "<leader>co" /* lua */ "vim.cmd.AerialOpen()" "Open Aerial")
        ];
    };

    colorful-menu.enable = true;

    rustaceanvim = {
      enable = true;
      settings = {
        tools.enable_clippy = false;
        server = {
          on_attach = lib.nixvim.mkRaw ''
            function(client, bufnr)
              vim.keymap.set("n", "K", function()
                vim.cmd.RustLsp({ "hover", "actions" })
              end, { buffer = bufnr, desc = "Rust hover actions" })
              vim.keymap.set("n", "<leader>cc", function()
                Snacks.terminal("cargo run", { cwd = client.config.root_dir })
              end, { buffer = bufnr, desc = "Cargo run" })
              vim.keymap.set("n", "<leader>cC", function()
                vim.cmd.RustLsp({ "flyCheck", "run" })
              end, { buffer = bufnr, desc = "Run Clippy diagnostics" })
            end
          '';
          default_settings.rust-analyzer = {
            check = {
              command = "clippy";
              workspace = true;
            };
            checkOnSave = true;
            files.excludeDirs = [
              ".git"
              ".cargo"
              "target"
              ".direnv"
            ];
          };
          settings = lib.nixvim.mkRaw ''
            function(project_root, default_settings)
              local settings = require("rustaceanvim.config.server").load_rust_analyzer_settings(
                project_root,
                { default_settings = default_settings }
              )
              local project_settings = require("neoconf").get(
                "lspconfig.rust_analyzer",
                {},
                { file = project_root }
              )
              project_settings = require("neoconf.settings").expand(project_settings)
              return vim.tbl_deep_extend("force", settings, project_settings)
            end
          '';
        };
      };
    };
    lsp-signature = {
      enable = true;
      settings = {
        floating_window = false;
        hint_prefix = "";
        toggle_key = "<C-s>";
      };
    };
    fidget.enable = true;

    blink-cmp = {
      enable = true;
      settings = {
        snippets.preset = "default";
        cmdline = {
          keymap = {
            "<Tab>" = [
              "show"
              "accept"
            ];
          };
          completion = {
            ghost_text.enabled = true;
            menu = {
              auto_show = true;
              draw = {
                columns = {
                  __unkeyed-1 = {
                    __unkeyed-1 = "kind_icon";
                  };
                  __unkeyed-2 = {
                    __unkeyed-1 = "label";
                    gap = 1;
                  };
                };
              };
            };
          };
        };
        keymap = {
          preset = "super-tab";
          "<C-y>" = [ "select_and_accept" ];
          "<CR>" = [
            "accept"
            "fallback"
          ];
        };
        completion.menu.draw.components.label = {
          text = lib.nixvim.mkRaw ''
            function(ctx)
              return require("colorful-menu").blink_components_text(ctx)
            end
          '';
          highlight = lib.nixvim.mkRaw ''
            function(ctx)
              return require("colorful-menu").blink_components_highlight(ctx)
            end
          '';
        };
        completion.trigger = {
          prefetch_on_insert = true;
          show_in_snippet = true;
        };
        sources.providers.lsp.async = true;
        signature.enabled = false;
      };
    };

    trouble.enable = true;
    tiny-inline-diagnostic.enable = true;
    nvim-lightbulb.enable = true;

    aerial = {
      enable = true;
      settings.on_attach = lib.nixvim.mkRaw ''
        function(bufnr)
          vim.keymap.set("n", "[s", "<cmd>AerialPrev<CR>", { buffer = bufnr, desc = "Previous symbol" })
          vim.keymap.set("n", "]s", "<cmd>AerialNext<CR>", { buffer = bufnr, desc = "Next symbol" })
        end
      '';
    };

    neoconf = {
      enable = true;
    };
  };
  extraFiles."plugin/ruff-workspace.lua".source = ./ruff-workspace.lua;
  extraConfigLua = ''
    vim.api.nvim_create_autocmd("LspAttach", {
      desc = "Show ty code actions before Ruff fixes",
      callback = function(event)
        if vim.bo[event.buf].filetype ~= "python" then return end

        local select = vim.ui.select
        vim.ui.select = function(items, opts, on_choice)
          if opts and opts.kind == "codeaction" then
            local slots, ty, ruff = {}, {}, {}
            for index, item in ipairs(items) do
              local ctx = type(item) == "table" and item.ctx
              local client = ctx and ctx.client_id and vim.lsp.get_client_by_id(ctx.client_id)
              if client and (client.name == "ty" or client.name == "ruff") then
                table.insert(slots, index)
                table.insert(client.name == "ty" and ty or ruff, item)
              end
            end
            -- Keep each server's order and leave other providers in their original slots.
            if #ty > 0 and #ruff > 0 then
              for i, item in ipairs(vim.list_extend(ty, ruff)) do
                items[slots[i]] = item
              end
            end
          end
          return select(items, opts, on_choice)
        end
        return true
      end,
    })

    do
      local method = "workspace/diagnostic"
      local requested = setmetatable({}, { __mode = "k" })

      local function request_initial(client)
        if client and not requested[client] and client:supports_method(method) then
          requested[client] = true
          vim.lsp.buf.workspace_diagnostics({ client_id = client.id })
        end
      end

      -- Some servers register diagnostics after LspAttach.
      local register = vim.lsp.handlers["client/registerCapability"]
      vim.lsp.handlers["client/registerCapability"] = function(err, result, ctx, config)
        local response = register(err, result, ctx, config)
        request_initial(vim.lsp.get_client_by_id(ctx.client_id))
        return response
      end

      vim.api.nvim_create_autocmd("LspAttach", {
        desc = "Request initial LSP workspace diagnostics",
        callback = function(event)
          request_initial(vim.lsp.get_client_by_id(event.data.client_id))
        end,
      })

      vim.api.nvim_create_autocmd("BufWritePost", {
        desc = "Refresh LSP workspace diagnostics after saving",
        callback = function(event)
          vim.schedule(function()
            for _, client in ipairs(vim.lsp.get_clients({ bufnr = event.buf, method = method })) do
              vim.lsp.buf.workspace_diagnostics({ client_id = client.id })
            end
          end)
        end,
      })
    end

    do
      local ok, lspconfig_util = pcall(require, "lspconfig.util")
      if ok and lspconfig_util.available_servers then
        local original_available_servers = lspconfig_util.available_servers
        lspconfig_util.available_servers = function(...)
          local servers = original_available_servers(...)
          local seen = {}
          for _, server in ipairs(servers) do
            seen[server] = true
          end
          for _, server in ipairs({ "jsonls", "lua_ls" }) do
            if not seen[server] then
              table.insert(servers, server)
            end
          end
          return servers
        end
      end
    end
  '';
  dependencies.rust-analyzer.enable = false;
}
