local options = {
    colorcolumn = CONFIG.opts.colorcolumn and "+0" or "", -- vertical column of same width as textwidth
    completeopt = "menu,menuone,noselect", -- list of options for insert mode completion (for nvim-cmp)
    conceallevel = 0, -- so that `` is visible in markdown files
    cursorline = CONFIG.ui.cursorline, -- highlight current line
    expandtab = CONFIG.opts.spaces_over_tabs, -- use spaces instead of tabs
    fileencoding = "utf-8", -- the encoding written to a file
    hlsearch = false, -- highlight all matches on previous search pattern
    ignorecase = true, -- ignore case in search patterns
    inccommand = "split", -- show effects of :substitute in a preview window
    mouse = "a", -- enable the mouse
    number = true, -- print line numbers
    relativenumber = true, -- set relative numbered lines
    ruler = true, -- show the line and column number of the cursor position in the bottom right
    scrolloff = 4, -- start scrolling when 4 lines away from the bottom
    shiftwidth = CONFIG.opts.tabwidth, -- the number of spaces inserted for each indentation level
    showcmd = true, -- show partial commands in the last line of the screen
    showmatch = true, -- show matching brackets
    showmode = false, -- dont show mode since we have a statusline
    sidescrolloff = 8, --  start scrolling when 8 chars away from the sides
    signcolumn = "yes", -- always show the sign column, otherwise it would shift the text each time
    smartcase = true, -- except when using capital letters
    smartindent = true, -- do smart autoindenting when starting a new line
    spell = false, -- enable or disable spellcheck
    spelllang = "en", -- languages used in spellcheck, install new from https://www.mirrorservice.org/pub/vim/runtime/spell/
    splitkeep = "screen", -- keep the text on the same screen line when working with splits
    splitright = true, -- force all vertical splits to go to the right of current window
    swapfile = false, -- don't create a swapfile
    tabstop = CONFIG.opts.tabwidth, -- insert 4 spaces for a <Tab>
    termguicolors = true, -- set term gui colors (most terminals support this)
    textwidth = 80, -- maximum width of text that is being inserted, used by `gq` command (can be modified by editorconfig)
    timeoutlen = 500, -- time to wait for a mapped sequence to complete (in milliseconds) (default: 1000)
    undofile = true, -- enable undo history
    undolevels = 10000, -- maximum number of changes that can be undone
    updatetime = 200, -- faster completion (4000ms default)
    virtualedit = "block", -- allows cursor to move where there is no text in visual block mode
    winborder = CONFIG.ui.border, -- the default border style of floating windows
    winminwidth = 5, -- minimum window width
    wrap = CONFIG.opts.word_wrap, -- display lines as one long line
    -- confirm = true -- confirm to save changes before exiting modified buffer
    -- splitbelow = true, -- force all horizontal splits to go below current window
    -- writebackup = false, -- if a file is being edited by another program (or was written to file while editing with another program), it is not allowed to be edited
    -- cmdheight = 2, -- more space in the neovim command line for displaying messages
    -- pumblend = 10 -- popup blend
    -- pumheight = 10 -- maximum number of entries in a popup
    -- showtabline = 2, -- always show tabs
}

for k, v in pairs(options) do
    vim.api.nvim_set_option_value(k, v, {})
end

-- Clipboard: native integration locally, yank-only OSC 52 over SSH.
local is_ssh = vim.env.SSH_CONNECTION ~= nil or vim.env.SSH_TTY ~= nil
if is_ssh then
    -- Keep p/P, deletes, and changes on Neovim's internal registers.
    vim.opt.clipboard = ""
    local copy = require("vim.ui.clipboard.osc52").copy("+")
    vim.api.nvim_create_autocmd("TextYankPost", {
        group = vim.api.nvim_create_augroup("SSHClipboard", { clear = true }),
        desc = "Forward yanks to the local clipboard over SSH",
        callback = function()
            local lines = vim.v.event.regcontents
            if vim.v.event.operator == "y" and type(lines) == "table" then
                copy(lines)
            end
        end,
    })
else
    -- Schedule the setting after `UiEnter` because it can increase startup-time (© kickstart.nvim)
    vim.schedule(function()
        vim.opt.clipboard = "unnamedplus"
    end)
end

-----------------------------------------------------------------------------------------------------------------------
-- Settings for Neovide or GUI nvim
-----------------------------------------------------------------------------------------------------------------------
if vim.g.neovide or vim.fn.has("gui_running") == 1 then
    -- vim.opt.guifont = "JetBrainsMono Nerd Font Mono:h12"
    -- vim.opt.guifont = "BlexMono Nerd Font Mono:h14"
    -- vim.opt.guifont = "CaskaydiaCove Nerd Font Mono:h14"
    -- vim.opt.guifont = "GeistMono Nerd Font Mono:h14"
    vim.opt.guifont = "Maple Mono NF:h14"
    vim.api.nvim_create_user_command("FontSize", function(cmd)
        local current_font = vim.o.guifont
        -- no gui font set (shouldn't be the case but still checking)
        if current_font == "" then
            return
        end

        local parts = vim.split(vim.trim(cmd.args), "%s+")
        -- more than 1 argument
        if #parts > 1 then
            return
        end

        local font_parts = vim.split(current_font, ":")
        if #parts == 1 and parts[1] ~= "" then
            -- argument not a number
            if not tonumber(parts[1]) then
                return
            end
            -- set the font size to the given one
            vim.opt.guifont = font_parts[1] .. ":h" .. parts[1]
        else
            -- toggle sizes between 14 and 12
            local new_size = font_parts[2] == "h14" and "h12" or "h14"
            vim.opt.guifont = font_parts[1] .. ":" .. new_size
        end
    end, { nargs = "?", desc = "Update gui font size" })
end
if vim.g.neovide then
    vim.g.neovide_opacity = CONFIG.ui.transparent_background and 0.75 or 1
    -- vim.g.neovide_normal_opacity = 0.75

    -- vim.g.neovide_cursor_trail_legnth = 0
    -- vim.g.neovide_cursor_animation_length = 0
end
-----------------------------------------------------------------------------------------------------------------------

-----------------------------------------------------------------------------------------------------------------------
-- UI characters
-----------------------------------------------------------------------------------------------------------------------
-- List mode (`:h 'list'`)
vim.opt.list = true
vim.opt.listchars = {
    eol = "↲", -- "↴", "⤶", ""
    nbsp = "␣", -- ""
    tab = "󰌒 ", -- "▸ ", "󰌒 ", "<->"
    trail = " ",
    -- lead = "⋅", -- "␣", "", "_"
}

local icons = require("core.icons").nav
-- fillchars (`:h 'fillchars'`)
vim.opt.fillchars = {
    eob = " ", -- empty lines at the end of a buffer
    -- fold = " ", -- filling 'foldtext'
    foldopen = icons.ArrowOpen, -- mark the beginning of a fold
    foldclose = icons.ArrowClosed, -- show a closed fold
    foldsep = " ", -- open fold middle marker
    -- msgsep = "─", -- message separator 'display'
}
-----------------------------------------------------------------------------------------------------------------------

-- Folding.
vim.o.foldcolumn = "1"
vim.o.foldlevelstart = 0 -- 0 (all folds closed), 1 (some folds closed), 99 (no folds closed)
-- vim.o.foldmethod = "expr" -- "manual", "indent", "expr", "marker", "syntax", "diff",
-- vim.wo.foldtext = 'v:lua.vim.treesitter.foldtext()'
-- vim.wo.foldexpr = 'v:lua.vim.treesitter.foldexpr()'

-- Diff mode settings.
-- Setting the context to a very large number disables folding.
-- vim.opt.diffopt:append 'vertical,context:99'

-- Disable search count wrap and startup messages
vim.opt.shortmess:append("sI")

-- Disable health checks for these providers
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_node_provider = 0

-- "o" gets overwritten on startup, so I have an autocommand to fix it
-- see https://vi.stackexchange.com/questions/9366/set-formatoptions-in-vimrc-is-being-ignored
-- To see what the options are use :h fo-table
vim.opt.formatoptions = vim.opt.formatoptions - {
    "a", -- Auto formatting is BAD.
    "t", -- Don't auto format my code. I got linters for that.
    "o", -- O and o don't continue comments
    "2", -- I'm not in gradeschool anymore
}
vim.opt.formatoptions = vim.opt.formatoptions + {
    c = true, -- In general, I like it when comments respect textwidth
    q = true, -- Allow formatting comments w/ gq
    r = true, -- But do continue when pressing enter.
    n = true, -- Indent past the formatlistpat, not underneath it.
    j = true, -- Auto-remove comments if possible.
}

local com = function(new, old)
    vim.api.nvim_create_user_command(new, old, {})
end

com("Q", "q")
com("Qa", "qa")
com("X", "x")
com("W", "w")
