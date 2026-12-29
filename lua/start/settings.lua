local border = {
    { '┌', 'FloatBorder' },
    { '─', 'FloatBorder' },
    { '┐', 'FloatBorder' },
    { '│', 'FloatBorder' },
    { '┘', 'FloatBorder' },
    { '─', 'FloatBorder' },
    { '└', 'FloatBorder' },
    { '│', 'FloatBorder' },
}

function Set_basic_settings()
    -- Set <space> as the leader key
    -- See `:help mapleader`
    --  NOTE: Must happen before plugins are loaded (otherwise wrong leader will be used)
    vim.g.mapleader = ' '
    vim.g.maplocalleader = ' '

    -- Make line numbers default
    vim.opt.number = true

    -- Enable mouse mode, can be useful for resizing splits for example!
    vim.opt.mouse = 'a'

    -- Show the current mode
    vim.opt.showmode = true

    -- Sync clipboard between OS and Neovim.
    --  Remove this option if you want your OS clipboard to remain independent.
    --  See `:help 'clipboard'`
    vim.opt.clipboard = 'unnamedplus'

    -- Pick the clipboard for the current environment: SSH, WSL or local Wayland.
    -- SSH comes first so that it also wins when connecting to a WSL machine.
    if vim.env.SSH_TTY or vim.env.SSH_CONNECTION then
        -- Over SSH, yanks are sent to the clipboard of the local machine through
        -- the terminal (OSC 52). Many terminals (e.g. Windows Terminal) refuse
        -- OSC 52 reads, so `p` uses the last yank made in this Neovim instead.
        -- To paste from the local machine, use the terminal's paste (Ctrl+Shift+V).
        local osc52 = require('vim.ui.clipboard.osc52')
        local last = { ['+'] = { { '' }, 'v' }, ['*'] = { { '' }, 'v' } }

        local function copy(reg)
            local send = osc52.copy(reg)
            return function(lines, regtype)
                last[reg] = { lines, regtype }
                send(lines)
            end
        end

        local function paste(reg)
            return function() return last[reg] end
        end

        vim.g.clipboard = {
            name = 'OSC 52 (copy only)',
            copy = { ['+'] = copy('+'), ['*'] = copy('*') },
            paste = { ['+'] = paste('+'), ['*'] = paste('*') },
        }
    elseif vim.fn.has('wsl') == 1 then
        vim.g.clipboard = {
            name = "WslClipboard",
            copy = { ["+"] = "clip.exe", ["*"] = "clip.exe", },
            paste = {
                ["+"] =
                'powershell.exe -NoLogo -NoProfile -c [Console]::Out.Write($(Get-Clipboard -Raw).tostring().replace("`r", ""))',
                ["*"] =
                'powershell.exe -NoLogo -NoProfile -c [Console]::Out.Write($(Get-Clipboard -Raw).tostring().replace("`r", ""))',
            },
            cache_enabled = 0,
        }
    else
        vim.g.clipboard = {
            name = 'wl-clipboard',
            copy = { ['+'] = 'wl-copy', ['*'] = 'wl-copy', },
            paste = { ['+'] = 'wl-paste', ['*'] = 'wl-paste', },
            cache_enabled = 0,
        }
    end

    -- Enable break indent
    vim.opt.breakindent = true

    -- Save undo history
    vim.opt.undofile = true

    -- Configure how new splits should be opened
    vim.opt.splitright = true
    vim.opt.splitbelow = true

    -- Sets how neovim will display certain whitespace in the editor.
    --  See :help 'list'
    --  and :help 'listchars'
    vim.opt.list = true
    vim.opt.listchars = { tab = '▸ ', trail = '·', nbsp = '␣' }

    -- Set the tab settings
    vim.opt.expandtab = true -- Use spaces instead of tabs
    vim.opt.tabstop = 4      -- Number of spaces that a <Tab> in the file counts for

    -- when you use the '>>' or '<<' operators to add or remove
    -- indentation to an already existing line/block of code
    vim.opt.shiftwidth = 4 -- Finally, the third option, shiftwidth manages the indentation

    -- Preview substitutions live, as you type!
    vim.opt.inccommand = 'split'

    -- Show which line your cursor is on
    -- vim.opt.cursorline = true

    -- Minimal number of screen lines to keep above and below the cursor.
    vim.opt.scrolloff = 15


    -- Set relative numbers
    vim.opt.relativenumber = true

    -- Set column indicator at 80
    -- vim.opt.colorcolumn = { 80 }

    vim.opt.wrap = true

    vim.opt.foldenable = true

    -- Specify how the border looks like

    -- vim.lsp.with was removed in Neovim 0.11+; pass float options to the
    -- buf functions instead (this also applies to the default `K` mapping).
    local hover = vim.lsp.buf.hover
    vim.lsp.buf.hover = function(opts)
        return hover(vim.tbl_extend("keep", opts or {}, {
            border = border,
            max_width = 80,
            max_height = 20,
            focusable = false,
            close_events = { "BufLeave", "CursorMoved", "InsertEnter", "FocusLost" },
        }))
    end

    local signature_help = vim.lsp.buf.signature_help
    vim.lsp.buf.signature_help = function(opts)
        return signature_help(vim.tbl_extend("keep", opts or {}, {
            border = border,
            max_width = 80,
            max_height = 20,
            focusable = false,
        }))
    end

    vim.diagnostic.config({
        float = {
            border = border,
            max_width = 80,
            max_height = 20,
            focusable = false,
        },
    })

    vim.opt.termguicolors = true

    -- Enhanced border styling for better visibility
    vim.api.nvim_create_autocmd("ColorScheme", {
        pattern = "*",
        callback = function()
            -- Set border colors that work with most themes
            vim.api.nvim_set_hl(0, "FloatBorder", {
                fg = vim.fn.synIDattr(vim.fn.synIDtrans(vim.fn.hlID("Comment")), "fg#"),
                bg = vim.fn.synIDattr(vim.fn.synIDtrans(vim.fn.hlID("Normal")), "bg#")
            })
            vim.api.nvim_set_hl(0, "NormalFloat", {
                bg = vim.fn.synIDattr(vim.fn.synIDtrans(vim.fn.hlID("Normal")), "bg#")
            })
        end,
    })
end

return {
    Set_basic_settings = Set_basic_settings,
    border = border,
}
