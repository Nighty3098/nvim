local is_windows = vim.fn.has("win32") == 1
local vault_path = is_windows and "C:/Users/Nighty/Desktop/MY_NOTES" or "/home/nighty/MY_NOTES"

return {
    "obsidian-nvim/obsidian.nvim",
    version = "*",
    ft = "markdown",
    dependencies = {
        "nvim-lua/plenary.nvim",
        "nvim-telescope/telescope.nvim",
        -- "saghen/blink.cmp", -- autocomplete
    },
    opts = {
        legacy_commands = false,
        workspaces = {
            {
                name = "personal",
                path = vault_path,
            },
        },
    },
}
