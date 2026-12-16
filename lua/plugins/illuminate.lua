-- highlight current word and its matches (vscode style)
return {
    "RRethy/vim-illuminate",
    cond = CONFIG.plugins.illuminate,
    event = { "BufReadPost", "BufNewFile" },
    keys = {
        { "]]", desc = "Next Reference" },
        { "[[", desc = "Prev Reference" },
    },
    opts = {
        disable_keymaps = true,
        delay = 200,
        large_file_cutoff = 2000,
        large_file_overrides = {
            providers = { "lsp" },
        },
        filetypes_denylist = require("core.util").get_disabled_filetypes(),
    },
    config = function(_, opts)
        local illuminate = require("illuminate")
        illuminate.configure(opts)

        -- The plugin creates default mappings before Lazy runs config().
        for _, mapping in ipairs({
            { "n", "<M-n>", illuminate.goto_next_reference },
            { "n", "<M-p>", illuminate.goto_prev_reference },
            { "o", "<M-i>", illuminate.textobj_select },
            { "x", "<M-i>", illuminate.textobj_select },
        }) do
            if vim.fn.maparg(mapping[2], mapping[1], false, true).callback == mapping[3] then
                vim.keymap.del(mapping[1], mapping[2])
            end
        end

        vim.keymap.set("n", "<leader>oi", function()
            require("illuminate").toggle()
        end, { desc = "Toggle Vim [I]lluminate" })

        local function map(key, dir, buf)
            vim.keymap.set("n", key, function()
                require("illuminate")["goto_" .. dir .. "_reference"](false)
            end, { desc = dir:sub(1, 1):upper() .. dir:sub(2) .. " Reference", buf = buf })
        end

        map("]]", "next")
        map("[[", "prev")

        -- also set it after loading ftplugins, since a lot overwrite [[ and ]]
        vim.api.nvim_create_autocmd("FileType", {
            callback = function()
                local buf = vim.api.nvim_get_current_buf()
                map("]]", "next", buf)
                map("[[", "prev", buf)
            end,
        })

        -- replace underline with highlight (no need since astrotheme supports this now)
        -- local hl = vim.api.nvim_set_hl
        -- local color = "#31363d" -- color taken from primer.nvim
        -- hl(0, "IlluminatedWordRead", { fg = "NONE", bg = color })
        -- hl(0, "IlluminatedWordWrite", { fg = "NONE", bg = color })
        -- hl(0, "IlluminatedWordText", { fg = "NONE", bg = color })
    end,
}
