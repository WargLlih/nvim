-- Basic stuffs
require("start.settings").Set_basic_settings()

-- Setup plugings
require("start.lazy-pkgmg").Start_lazy()
require("start.lazy-pkgmg").Setup_plugings()

-- My keymaps
require("keymap.general").Quality_of_life()
require("keymap.general").Editor()

-- Custom modules
require("custom.terminals")

-- Auto functions
require("auto.cmd").Text_highlight()

vim.api.nvim_set_hl(0, "Normal", { bg = "none" })
vim.api.nvim_set_hl(0, "NormalFloat", { bg = "none" })
