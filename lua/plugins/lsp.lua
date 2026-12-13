-- LSP Server Settings
-- Servers listed here will be autoinstalled
--
-- To add a server:
-- 1. Find it in [Neovim LspConfig Configs]
-- 2. Find it in [Mason Registry]
-- 3. Add a new entry to the servers table below:
--      <lspconfig-name> = { name = "<mason-name>" },
--    where <lspconfig-name> is the name of the lua file for that server
--    and <mason-name> is the name of the mason package in the registry
-- Note:
-- - The `name` variable in the new entry is only required when it differs from the <lspconfig-name>
-- - Server config goes under the `settings` variable
-- - Conditions for installing and enabling the server go under the `cond` variable
--
-- To add a formatter/linter:
-- 1. Find it in [Mason Registry]
-- 2. Add a new entry to the formatters/linters table below:
--      <mason-name> = {},
--    where <mason-name> is the name of the mason package in the registry;
--    optionally put conditions for installing the formatter/linter
--    under the `cond` variable
-- 3. Configure conform.nvim and/or nvim-lint accordingly
--
-- [Neovim LspConfig Docs]: https://github.com/neovim/nvim-lspconfig/blob/master/doc/configs.md
-- [Neovim LspConfig Configs]: https://github.com/neovim/nvim-lspconfig/tree/master/lsp
-- [Mason Registry]: https://mason-registry.dev/registry/list
local servers = {
    gopls = {
        cond = vim.fn.executable("go") == 1,
        settings = {
            gopls = {
                analyses = {
                    unusedparams = true,
                },
                staticcheck = true,
                gofumpt = true,
            },
        },
    },
    rust_analyzer = {
        name = "rust-analyzer",
        cond = vim.fn.executable("cargo") == 1,
        settings = {
            ["rust-analyzer"] = {
                diagnostics = {
                    enable = false,
                },
            },
        },
    },
    -- For now disabled in favor of python-lsp-server
    -- basedpyright = {
    --     name = "basedpyright",
    --     settings = {
    --         -- Docs: https://docs.basedpyright.com/latest/configuration/language-server-settings/
    --         basedpyright = {
    --             disableOrganizeImports = false, -- prefer usort instead
    --         },
    --     },
    -- },
    pylsp = {
        name = "python-lsp-server",
        settings = {
            -- Docs: https://github.com/python-lsp/python-lsp-server/blob/develop/CONFIGURATION.md
            pylsp = {
                -- configurationSources = { "flake8" }, -- (one of: 'pycodestyle', 'flake8')
                plugins = {
                    pycodestyle = {
                        ignore = { "E501", "W503" }, -- ignore long lines and old line break rule
                    },
                    yapf = { enabled = false },
                    -- autopep8 = { enabled = false },
                    -- mccabe = { enabled = false },
                    -- preload = { enabled = false },
                    -- pycodestyle = { enabled = false },
                    -- pyflakes = { enabled = false },

                    -- flake8 = { enabled = true },
                    -- pydocstyle = { enabled = true },
                    -- pylint = { enabled = true },
                    -- rope_autoimport = { enabled = true },
                },
            },
        },
    },
    bashls = {
        name = "bash-language-server",
        cond = not ON_INFERIOR_OS and vim.fn.executable("node") == 1, -- requires node to work
        filetypes = { "bash", "sh", "zsh" },
    },
    marksman = {}, -- markdown
    -- markdown_oxide = { name = "markdown-oxide" }, -- markdown
    -- harper-ls = {}, -- grammar checker for devs
    dockerls = { name = "dockerfile-language-server", cond = not ON_INFERIOR_OS },
    just = { name = "just-lsp" }, -- `just` command runner

    html = { name = "html-lsp" },
    cssls = { name = "css-lsp", cond = not ON_INFERIOR_OS },
    emmet_ls = { name = "emmet-ls", cond = not ON_INFERIOR_OS },
    tailwindcss = { name = "tailwindcss-language-server", cond = not ON_INFERIOR_OS },
    ts_ls = { name = "typescript-language-server", not ON_INFERIOR_OS }, -- Extended: https://github.com/pmizio/typescript-tools.nvim
    vue_ls = { name = "vue-language-server", cond = not ON_INFERIOR_OS }, -- vue-language-server
    -- graphql = { name = "graphql-language-service-cli", cond = not ON_INFERIOR_OS },
    jsonls = { name = "json-lsp" },
    lemminx = { name = "lemminx", cond = not ON_INFERIOR_OS }, -- xml language server

    -- yamlls = { name = "yaml-language-server" },
    -- texlab = {}, -- latex
    tinymist = { cond = vim.fn.executable("typst") == 1 }, -- typst
    -- quickshell config files
    qmlls = {
        cond = vim.fn.executable("qs") == 1,
        -- Mason’s `qmlls` is missing `libodbc.so.2`, use the one installed with quickshell
        install = false,
        cmd = { "qmlls6" },
        filetypes = { "qml" },
    },
    -- julials = { name = "julia-lsp" },
    -- ansiblels = { name = "ansible-language-server" },
    vimls = { name = "vim-language-server" },
    lua_ls = {
        name = "lua-language-server",
        -- version = "3.15.0",
        -- cmd = {...}, -- Override the default command used to start the server
        -- filetypes = { ...}, -- Override the default list of associated filetypes for the server
        -- capabilities = {}, -- Override fields in capabilities. Can be used to disable certain LSP features.
        settings = { -- Override the default settings passed when initializing the server.
            -- Docs: https://luals.github.io/wiki/settings/
            Lua = {
                completion = {
                    -- "Disable" - Only show function name (default)
                    -- "Both" - Show function name and snippet
                    -- "Replace" - Only show the call snippet
                    callSnippet = "Replace",
                },

                diagnostics = {
                    globals = {
                        "vim",
                        -- awesomewm
                        "awesome",
                        "client",
                        "root",
                        "screen",
                        "tag",
                        "mouse",
                    },
                    -- ignore Lua_LS's noisy `missing-fields` warnings
                    -- disable = { 'missing-fields' },
                },
                hint = {
                    enable = true,
                    setType = true,
                    -- semicolon = "Disable" -- default: "SameLine"
                },
                workspace = {
                    checkThirdParty = false,
                    -- INFO: I add all libraries in lazydev config in ./blink.lua
                },
            },
        },
    },

    powershell_es = {
        name = "powershell-editor-services",
        cond = vim.fn.executable("pwsh") == 1,
        bundle_path = vim.fs.joinpath(vim.fn.stdpath("data"), "mason", "packages", "powershell-editor-services"),
        settings = {
            powershell = {
                codeFormatting = {
                    preset = "Custom", -- using OTBS with additional config
                    newLineAfterCloseBrace = false, -- default: true
                    newLineAfterOpenBrace = false, -- default: true
                    addWhitespaceAroundPipe = true,
                    alignPropertyValuePairs = true,
                    autoCorrectAliases = false,
                    avoidSemicolonsAsLineTerminators = false,
                    ignoreOneLineBlock = true,
                    openBraceOnSameLine = true,
                    pipelineIndentationStyle = "NoIndentation",
                    trimWhitespaceAroundPipe = false,
                    useConstantStrings = false,
                    useCorrectCasing = false,
                    whitespaceAfterSeparator = true,
                    whitespaceAroundOperator = true,
                    whitespaceAroundPipe = true,
                    whitespaceBeforeOpenBrace = true,
                    whitespaceBeforeOpenParen = true,
                    whitespaceBetweenParameters = false,
                    whitespaceInsideBrace = true,
                },
            },
        },
    },
    omnisharp = { cond = vim.fn.executable("dotnet") == 1 and false },
}

local formatters = {
    usort = {}, -- better isort
    autopep8 = {},
    prettierd = {},
    stylua = {},
    shfmt = { cond = not ON_INFERIOR_OS }, -- "beautysh",
    mbake = { cond = not ON_INFERIOR_OS }, -- makefile formatter and linter
    typstyle = { cond = servers.tinymist.cond },
    gofumpt = { cond = servers.gopls.cond },
    csharpier = { cond = servers.omnisharp.cond },
}

local linters = {
    -- eslint_d = {}, -- need config file, annoying
    -- luacheck = {}, -- "selene",
    -- markdownlint = {},
    -- stylelint = {}, -- css linter
    shellcheck = { cond = not ON_INFERIOR_OS }, -- extends bashls
}

return {
    -- LSP Configuration & Plugins
    {
        "neovim/nvim-lspconfig",
        cond = CONFIG.lsp.enable_completion,
        event = { "BufReadPre", "BufNewFile" },
        dependencies = {
            "mason.nvim", -- need to be here otherwise it's never loaded
            -- "blink.cmp", -- for capabilities
            -- "snacks.nvim", -- used by some keymaps
            "inc-rename.nvim", -- needs to be here for the :IncRename command to be defined
            -- "tiny-code-action.nvim",
        },
        config = function()
            vim.api.nvim_create_autocmd("LspAttach", {
                group = vim.api.nvim_create_augroup("trimclain_lsp_attach", { clear = true }),
                callback = function(event)
                    local client = vim.lsp.get_client_by_id(event.data.client_id)
                    local methods = vim.lsp.protocol.Methods

                    -- configure diagnostics
                    local Icons = require("core.icons")
                    vim.diagnostic.config({
                        severity_sort = true,
                        underline = { severity = vim.diagnostic.severity.ERROR },
                        -- virtual_text = CONFIG.lsp.virtual_text and { spacing = 4, source = "if_many", prefix = "●" }
                        --     or false,
                        virtual_lines = CONFIG.lsp.virtual_text,
                        float = { border = CONFIG.ui.border, source = "if_many" },
                        update_in_insert = false,
                        signs = {
                            text = {
                                [vim.diagnostic.severity.ERROR] = Icons.diagnostics.Error,
                                [vim.diagnostic.severity.WARN] = Icons.diagnostics.Warn,
                                [vim.diagnostic.severity.INFO] = Icons.diagnostics.Info,
                                [vim.diagnostic.severity.HINT] = Icons.diagnostics.Hint,
                            },
                        },
                    })

                    -----------------------------------------------------------
                    -- Keymaps
                    -----------------------------------------------------------
                    local map = function(keys, func, desc)
                        vim.keymap.set("n", keys, func, {
                            noremap = true,
                            silent = true,
                            buf = event.buf,
                            desc = "LSP: " .. desc,
                        })
                    end

                    -- INFO:
                    -- These GLOBAL keymaps are created unconditionally when Nvim starts:
                    -- - "grn" is mapped in Normal mode to |vim.lsp.buf.rename()|
                    -- - "gra" is mapped in Normal and Visual mode to |vim.lsp.buf.code_action()|
                    -- - "grr" is mapped in Normal mode to |vim.lsp.buf.references()|
                    -- - "gri" is mapped in Normal mode to |vim.lsp.buf.implementation()|
                    -- - "grt" is mapped in Normal mode to |vim.lsp.buf.type_definition()|
                    -- - "gO" is mapped in Normal mode to |vim.lsp.buf.document_symbol()|
                    -- - CTRL-S is mapped in Insert mode to |vim.lsp.buf.signature_help()|
                    require("which-key").add({ "gr", group = "get-from-lsp" })

                    -- stylua: ignore start
                    if client and client:supports_method(methods.textDocument_definition) then
                        map("gd", function() require("snacks").picker.lsp_definitions() end, "Go to Definitions")
                    end
                    map("grr", function() require("snacks").picker.lsp_references() end, "References")
                    map("gri", function() require("snacks").picker.lsp_implementations() end, "Implementations")
                    map("grt", function() require("snacks").picker.lsp_type_definitions() end, "Type Definitions")
                    map("gO", function() require("snacks").picker.lsp_symbols() end, "Document Symbols")
                    -- stylua: ignore end

                    -- map("K", function()
                    --     -- Disable the 'No information available' notification in .tsx with hover on tailwind class
                    --     -- https://github.com/neovim/neovim/blob/25d3b92d071c77aec40f3e78d27537220fc68d70/runtime/lua/vim/lsp/handlers.lua#L360
                    --     vim.lsp.buf.hover({ silent = true })
                    -- end, "Hover")

                    if require("core.util").has_plugin("tiny-code-action.nvim") then
                        vim.keymap.set({ "n", "x" }, "gra", function()
                            ---@diagnostic disable-next-line: missing-parameter
                            require("tiny-code-action").code_action()
                        end, { noremap = true, silent = true, desc = "LSP: Tiny Code Action" })
                    end

                    if require("core.util").has_plugin("inc-rename.nvim") then
                        vim.keymap.set("n", "grn", function()
                            return ":IncRename " .. vim.fn.expand("<cword>")
                        end, { buf = event.buf, desc = "LSP: Rename", expr = true })
                    end

                    map("gl", vim.diagnostic.open_float, "Get Line Diagnostics")
                    map("gD", vim.lsp.buf.declaration, "Go to Declaration")

                    -- Diagnostic keymaps
                    local diagnostic_goto = function(next, severity)
                        return function()
                            vim.diagnostic.jump({
                                count = (next and 1 or -1) * vim.v.count1,
                                severity = severity and vim.diagnostic.severity[severity] or nil,
                                on_jump = function(_, buf)
                                    vim.diagnostic.open_float({ bufnr = buf, scope = "cursor", focus = false })
                                end,
                            })
                        end
                    end

                    map("[d", diagnostic_goto(false), "Previous [D]iagnostic")
                    map("]d", diagnostic_goto(true), "Next [D]iagnostic")
                    map("]e", diagnostic_goto(true, "ERROR"), "Next [E]rror")
                    map("[e", diagnostic_goto(false, "ERROR"), "Previous [E]rror")
                    map("]w", diagnostic_goto(true, "WARN"), "Next [W]arning")
                    map("[w", diagnostic_goto(false, "WARN"), "Previous [W]arning")

                    -- Inlay Hints
                    if client and client.server_capabilities.inlayHintProvider and vim.lsp.inlay_hint then
                        if CONFIG.ui.inlay_hints then
                            vim.lsp.inlay_hint.enable()
                        end
                        map("<leader>oh", function()
                            vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
                        end, "Toggle Inlay [H]ints")
                    end
                end,
            })
        end,
    },

    {
        "smjonas/inc-rename.nvim",
        opts = { preview_empty_name = false },
        main = "inc_rename",
    },

    {
        "rachartier/tiny-code-action.nvim",
        lazy = true,
        -- dependencies = { "plenary.nvim" },
        event = "LspAttach",
        opts = {
            picker = {
                "buffer",
                opts = {
                    auto_preview = true,
                    hotkeys = true,
                    -- Use numeric labels.
                    hotkeys_mode = function(titles)
                        return vim.iter(ipairs(titles))
                            :map(function(i)
                                return tostring(i)
                            end)
                            :totable()
                    end,
                },
            },
        },
    },

    -- cmdline tools and lsp servers
    {
        "mason-org/mason.nvim",
        cond = CONFIG.lsp.enable_completion,
        cmd = "Mason",
        keys = { { "<leader>M", "<cmd>Mason<cr>", desc = "Open Mason" } },
        config = function()
            local Icons = require("core.icons")
            require("mason").setup({
                ui = {
                    icons = {
                        package_installed = Icons.unicode.Check,
                        package_uninstalled = Icons.unicode.BallotX,
                        package_pending = Icons.unicode.OpenCircleArrowClockwise,
                    },
                    border = CONFIG.ui.border,
                },
            })

            ---------------------------------------------------------------------------------------
            -- Install All Mason Tools
            -- Alternative: "WhoIsSethDaniel/mason-tool-installer.nvim"
            ---------------------------------------------------------------------------------------
            local ensure_installed = vim.tbl_extend("error", servers, formatters, linters)
            -- need mason path added to PATH: vim.fs.joinpath(vim.fn.stdpath("data"), "mason")
            -- if vim.fn.executable("tree-sitter") == 0 then
            --     table.insert(ensure_installed, "tree-sitter-cli")
            -- end

            local function ensure_tool_installed(tool)
                local cond = ensure_installed[tool].cond
                local install = ensure_installed[tool].install
                local version = ensure_installed[tool].version
                if cond == false or install == false then
                    return
                end

                local mr = require("mason-registry")

                mr:on("package:install:success", function()
                    vim.defer_fn(function()
                        -- trigger FileType event to possibly load this newly installed LSP server
                        require("lazy.core.handler.event").trigger({
                            event = "FileType",
                            buf = vim.api.nvim_get_current_buf(),
                        })
                    end, 100)
                end)

                mr.refresh(function()
                    local p = mr.get_package(ensure_installed[tool].name or tool)

                    -- let me know how u doin
                    -- TODO: with Mason opened the notifications are duplicated. Can we fix this?
                    local notify = function(msg, lvl)
                        if not lvl then
                            lvl = vim.log.levels.INFO
                        end
                        vim.schedule(function()
                            vim.notify(msg, lvl, { title = "Mason Tool Installer" })
                        end)
                    end
                    -- notify(string.format('%s: installing', p.name))
                    p:once("install:success", function()
                        notify(string.format("%s: successfully installed", p.name))
                    end)
                    p:once("install:failed", function()
                        notify(string.format("%s: failed to install", p.name), vim.log.levels.ERROR)
                    end)

                    if not p:is_installed() then
                        if not p:is_installing() then
                            p:install({ version = version })
                        end
                    end
                end)
            end

            for tool_name, _ in pairs(ensure_installed) do
                ensure_tool_installed(tool_name)
            end

            ---------------------------------------------------------------------------------------
            -- Configure and Enable LSP Servers
            ---------------------------------------------------------------------------------------
            local function configure_and_enable(server, conf)
                if conf.cond == false then
                    return
                end

                conf.capabilities = require("blink.cmp").get_lsp_capabilities(conf.capabilities or {})
                vim.lsp.config(server, conf)
                vim.lsp.enable(server)
            end

            for server_name, server_settings in pairs(servers) do
                configure_and_enable(server_name, server_settings)
            end
        end,
    },
}
