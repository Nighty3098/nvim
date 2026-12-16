return {
    {
        "goolord/alpha-nvim",
        event = "VimEnter",
        enabled = true,
        init = false,
        opts = function()
            local dashboard = require("alpha.themes.dashboard")
            math.randomseed(os.time())

            local logos = {
                {
                    "     █████                       ███  ████",
                    "    ░░███                       ░░░  ░░███",
                    "  ███████   ██████  █████ █████ ████  ░███",
                    " ███░░███  ███░░███░░███ ░░███ ░░███  ░███",
                    "░███ ░███ ░███████  ░███  ░███  ░███  ░███",
                    "░███ ░███ ░███░░░   ░░███ ███   ░███  ░███",
                    "░░████████░░██████   ░░█████    █████ █████",
                    "  ░░░░░░░░  ░░░░░░     ░░░░░    ░░░░░ ░░░░░",
                },
            }

            local colors = { "String", "Identifier", "Keyword", "Number", "Special", "Type", "Function", "Constant" }
            local random_color = colors[math.random(#colors)]
            _G.alpha_random_color = random_color

            local random_logo = logos[math.random(#logos)]
            dashboard.section.header.val = random_logo
            dashboard.section.header.opts.hl = random_color

            dashboard.section.buttons.val = {
                dashboard.button(
                    "mn",
                    "   My Notes",
                    "<cmd>cd "
                        .. (vim.fn.has("win32") == 1 and "C:/Users/Nighty/Desktop/MY_NOTES" or "/home/nighty/MY_NOTES")
                        .. " | Alpha<cr>"
                ),
                dashboard.button("gg", "   LazyGit", "<cmd>:LazyGit<cr>"),
                dashboard.button("gc", "   Git commits", "<cmd>:Telescope git_commits<cr>"),
            }

            for _, button in ipairs(dashboard.section.buttons.val) do
                button.opts.hl = random_color
                button.opts.hl_shortcut = random_color
                button.opts.position = "center"
                button.opts.width = 25
            end

            dashboard.section.footer.opts.hl = random_color

            dashboard.config.layout = {
                {
                    type = "padding",
                    val = function()
                        local content_height = #random_logo + (#dashboard.section.buttons.val * 2) + 4
                        local win_height = vim.api.nvim_win_get_height(0)
                        local padding = math.floor((win_height - content_height) / 2)
                        return math.max(padding, 0)
                    end,
                },
                dashboard.section.header,
                { type = "padding", val = 2 },
                dashboard.section.buttons,
                { type = "padding", val = 1 },
                dashboard.section.footer,
            }

            return dashboard
        end,
        config = function(_, dashboard)
            if vim.o.filetype == "lazy" then
                vim.cmd.close()
                vim.api.nvim_create_autocmd("User", {
                    once = true,
                    pattern = "AlphaReady",
                    callback = function()
                        require("lazy").show()
                    end,
                })
            end

            require("alpha").setup(dashboard.config)

            vim.api.nvim_create_autocmd("User", {
                once = true,
                pattern = "LazyVimStarted",
                callback = function()
                    local stats = require("lazy").stats()
                    local ms = (math.floor(stats.startuptime * 100 + 0.5) / 100)
                    dashboard.section.footer.val = "Loaded "
                        .. stats.loaded
                        .. "/"
                        .. stats.count
                        .. " plugins in "
                        .. ms
                        .. "ms"
                    dashboard.section.footer.opts.hl = _G.alpha_random_color
                    pcall(vim.cmd.AlphaRedraw)
                end,
            })
        end,
    },
}
