return {
    -- preview colors in neovim
    {
        -- Alternative: https://github.com/brenoprata10/nvim-highlight-colors
        "catgoose/nvim-colorizer.lua",
        event = { "BufReadPost", "BufNewFile" },
        -- keys = {
        --     { "<leader>cr",  "<cmd>ColorizerReloadAllBuffers<cr>", desc = "ColorizeReload" },
        -- },
        config = function()
            require("colorizer").setup({
                lazy_load = true,
                options = {
                    parsers = {
                        css = true, -- Preset: enables names, hex (all), rgb, hsl, oklch
                        names = { enable = false }, -- disable names despite css preset
                        tailwind = {
                            enable = true,
                            update_names = false, -- Update tailwind_names color mapping from LSP results
                        },
                        xterm = { enable = true },
                    },
                    display = {
                        mode = "background", -- opts: "background", "foreground", "virtualtext"
                    },
                    -- update color values even if buffer is not focused
                    always_update = false,
                },
                filetypes = {
                    "*",
                    -- exclude lazy.nvim buffers
                    "!lazy",
                },
                -- all the sub-options of filetypes apply to buftypes
                buftypes = {
                    "*",
                    -- exclude prompt and popup buftypes from highlight
                    "!prompt",
                    "!popup",
                },
            })
        end,
    },

    -- color picker
    {
        "nvzone/minty",
        dependencies = "nvzone/volt",
        cmd = { "Shades", "Huefy" },
        keys = {
            { "<leader>dp", "<cmd>Huefy<cr>", desc = "Pick Color" },
        },
        opts = {
            huefy = { border = true, position = "center" },
            shades = { border = true, position = "center" },
        },
        config = function(_, opts)
            require("minty").setup(opts)

            local function color_at_cursor()
                local col = vim.api.nvim_win_get_cursor(0)[2]
                local line = vim.api.nvim_get_current_line()
                for start_pos, hex, end_pos in line:gmatch("()#(%x+)()") do
                    if (#hex == 3 or #hex == 6) and col >= start_pos - 1 and col < end_pos - 1 then
                        if #hex == 3 then
                            hex = hex:gsub("%x", "%0%0")
                        end
                        return hex, start_pos - 1, end_pos - 1
                    end
                end
                local insert_col = math.max(col, vim.fn.matchend(line, ".", col))
                return nil, insert_col, insert_col
            end

            -- Handle empty lines and short hex colors when opening either picker.
            local function hex_on_cursor()
                local hex = color_at_cursor()
                return hex
            end
            require("minty.utils").hex_on_cursor = hex_on_cursor

            -- Minty's default save only substitutes existing hex text. Also allow
            -- inserting a color, and replace only the occurrence under the cursor.
            for _, picker in ipairs({ "huefy", "shades" }) do
                require("minty." .. picker .. ".api").save_color = function()
                    local color = "#" .. require("minty." .. picker .. ".state").new_hex
                    require("volt").close()

                    local row = vim.api.nvim_win_get_cursor(0)[1]
                    local _, start_col, end_col = color_at_cursor()
                    vim.api.nvim_buf_set_text(0, row - 1, start_col, row - 1, end_col, { color })
                end
            end
        end,
    },
}
