local function augroup(name)
    return vim.api.nvim_create_augroup("trimclain/" .. name, { clear = true })
end

-- Check if we need to reload the file when it changed
vim.api.nvim_create_autocmd({ "FocusGained", "TermClose", "TermLeave" }, {
    command = "checktime",
    desc = "Check if we need to reload the file when it changed",
    group = augroup("checktime"),
})

-- Highlight on yank
local highlight_yank = vim.hl.hl_op or vim.hl.on_yank
vim.api.nvim_create_autocmd("TextYankPost", {
    callback = function()
        highlight_yank({
            -- higroup = "IncSearch",
            -- higroup = "Substitute",
            -- higroup = "Search",
            higroup = "Visual",
            timeout = 75,
            on_macro = true,
            on_visual = true,
            priority = 250,
        })
    end,
    desc = "Highlight text on yank",
    group = augroup("highlight_on_yank"),
})

-- Reason: I used to fatfinger q: isntead of :q, so I got annoyed,
-- and since I don't ever use command-line window yet, I instaquit.
vim.api.nvim_create_autocmd({ "CmdwinEnter" }, {
    command = "quit",
    desc = "Autoclose command-line window",
    group = augroup("autoclose_commandline_window"),
})

-- Resize splits if window got resized
vim.api.nvim_create_autocmd({ "VimResized" }, {
    command = "tabdo wincmd =",
    desc = "Resize splits if window got resized",
    group = augroup("resize_splits"),
})

-- Restore cursor position
vim.api.nvim_create_autocmd("BufReadPost", {
    callback = function(event)
        local row, col = unpack(vim.api.nvim_buf_get_mark(event.buf, '"'))
        if row > 0 and row <= vim.api.nvim_buf_line_count(event.buf) then
            vim.api.nvim_win_set_cursor(0, { row, col })
            vim.cmd.normal("zz")
        end
    end,
    desc = "Return to last known cursor position",
    group = augroup("restore_cursor_position"),
})

-- Toggle relative line number in insert mode
local line_numbers_group = augroup("toggle_relative_line_numbers")
vim.api.nvim_create_autocmd({ "BufEnter", "FocusGained", "InsertLeave", "CmdlineLeave", "WinEnter" }, {
    group = line_numbers_group,
    desc = "Toggle relative line numbers on",
    callback = function()
        if vim.wo.nu and not vim.startswith(vim.api.nvim_get_mode().mode, "i") then
            vim.wo.relativenumber = true
        end
    end,
})
vim.api.nvim_create_autocmd({ "BufLeave", "FocusLost", "InsertEnter", "CmdlineEnter", "WinLeave" }, {
    group = line_numbers_group,
    desc = "Toggle relative line numbers",
    callback = function(args)
        if vim.wo.number then
            vim.wo.relativenumber = false
        end
        -- Redraw here to avoid having to first write something for the line numbers to update.
        if args.event == "CmdlineEnter" then
            if not vim.tbl_contains({ "@", "-" }, vim.v.event.cmdtype) then
                vim.cmd.redraw()
            end
        end
    end,
})

-- Trim whitespace on save
vim.api.nvim_create_user_command("TrimWhitespace", function()
    -- local view = vim.fn.winsaveview()
    vim.cmd([[%s/\s\+$//e]])
    -- vim.fn.winrestview(view)
end, {})
vim.api.nvim_create_autocmd("BufWritePre", {
    callback = function()
        if
            (vim.b.editorconfig and not vim.b.editorconfig.trim_trailing_whitespace) -- vim.b.editorconfig can be nil
            and vim.bo.filetype ~= "markdown"
        then
            vim.cmd("TrimWhitespace")
        end
    end,
    desc = "Delete useless whitespace when saving the file",
    group = augroup("trim_whitespace_on_save"),
})

-- Fix formatoptions since they get overwritten (see options.lua:65)
vim.api.nvim_create_autocmd("BufEnter", {
    callback = function()
        vim.opt_local.formatoptions:remove("o")
    end,
    desc = "Fix formatoptions",
    group = augroup("fix_formatoptions"),
})

-- Close these filetypes with a single keypress instead of :q
vim.api.nvim_create_autocmd({ "FileType" }, {
    pattern = require("core.util").get_disabled_filetypes("close_with_q"),
    callback = function(event)
        vim.bo[event.buf].buflisted = false
        vim.keymap.set("n", "q", "<cmd>quit<cr>", { buf = event.buf, silent = true })
    end,
    desc = "Set these filetypes to close with q-press and to not be in the buffers list",
    group = augroup("close_with_q"),
})

-- Enable spell and wrap in following filetypes
vim.api.nvim_create_autocmd({ "FileType" }, {
    pattern = { "markdown", "NeogitCommitMessage" },
    callback = function(event)
        if vim.bo[event.buf].buftype ~= "nofile" then
            vim.opt_local.spell = true
            vim.opt_local.wrap = true
        end
    end,
    desc = "Enable word wrap and spellcheck in markdown and gitcommit filetypes",
    group = augroup("enable_spell_wrap"),
})

-- Hide cursorline in insert mode
if CONFIG.ui.cursorline then
    local cursorline_toggle = augroup("cursorline_toggle")
    vim.api.nvim_create_autocmd({ "InsertLeave", "WinEnter" }, {
        pattern = "*",
        command = "set cursorline",
        desc = "Enable cursorline in normal mode",
        group = cursorline_toggle,
    })
    vim.api.nvim_create_autocmd({ "InsertEnter", "WinLeave" }, {
        pattern = "*",
        command = "set nocursorline",
        desc = "Disable cursorline in insert mode",
        group = cursorline_toggle,
    })
end

-- Fix a bug with kitty and cmdheight on kitty(vim) resize
-- Apparently this exists also on ghostty.
-- Steps to reproduce:
-- 1. Open a typst file (also works with markdown)
-- 2. Open a preview with my config (important to open a browser in a new window, forcing WM to resize both)
-- 3. Either already, or after closing the browser, opening/closing any other new window in the same workspace
--    will lead to the bug.
vim.api.nvim_create_autocmd({ "VimResized", "WinResized" }, {
    callback = function(event)
        local old_cmdheight = vim.o.cmdheight
        if old_cmdheight > 1 then
            -- TODO: create an issue upstream someday
            -- vim.notify(
            --     "Event fired: " .. event.event .. "\nResizing cmdheight from " .. old_cmdheight,
            --     vim.log.levels.INFO,
            --     { title = "Thank You Kitty and Neovim" }
            -- )
            vim.opt.cmdheight = 1
        end
    end,
    desc = "Fix nvim/kitty bug with cmdheight on vim resize",
    group = augroup("fix_nvim_bug_with_cmdheight"),
})

-----------------------------------------------------------------------------------------------------------------------
-- Filetypes
-----------------------------------------------------------------------------------------------------------------------

vim.filetype.add({
    extension = {
        anki = "anki",
    },
    filename = {
        ["ankitemp"] = "anki",
    },
})
