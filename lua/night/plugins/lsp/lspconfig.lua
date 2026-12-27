return {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
        { "antosha417/nvim-lsp-file-operations", config = true },
        "williamboman/mason-lspconfig.nvim",
    },
    config = function()
        local capabilities = require("blink.cmp").get_lsp_capabilities()

        local signs = { Error = " ", Warn = " ", Hint = "󰠠 ", Info = " " }
        for type, icon in pairs(signs) do
            local hl = "DiagnosticSign" .. type
            vim.fn.sign_define(hl, { text = icon, texthl = hl, numhl = "" })
        end

        vim.lsp.config("*", {
            capabilities = capabilities,
        })

        vim.lsp.config("svelte", {
            on_attach = function(client, bufnr)
                vim.api.nvim_create_autocmd("BufWritePost", {
                    pattern = { "*.js", "*.ts" },
                    callback = function(ctx)
                        client:notify("$/onDidChangeTsOrJsFile", { uri = ctx.match })
                    end,
                })
            end,
        })

        vim.lsp.config("graphql", {
            filetypes = { "graphql", "gql", "svelte", "typescriptreact", "javascriptreact" },
        })

        vim.lsp.config("emmet_ls", {
            filetypes = {
                "html",
                "typescriptreact",
                "javascriptreact",
                "css",
                "sass",
                "scss",
                "less",
                "svelte",
            },
        })

        vim.lsp.config("lua_ls", {
            settings = {
                Lua = {
                    diagnostics = { globals = { "vim" } },
                    completion = { callSnippet = "Replace" },
                },
            },
        })

        -- clangd: C/C++ (adaptive compile_commands.json discovery for CMake projects,
        -- including FetchContent deps like nlohmann/json once cmake has been configured)
        local function find_compile_commands_dir(root)
            local candidates = {
                "build",
                "build/Debug",
                "build/Release",
                "build/debug",
                "build/release",
                "out/build",
                "out/build/debug",
                "out/build/release",
                "cmake-build-debug",
                "cmake-build-release",
                "cmake-build",
                "_build",
                ".build",
            }
            if vim.uv.fs_stat(root .. "/compile_commands.json") then
                return root
            end
            for _, dir in ipairs(candidates) do
                local path = root .. "/" .. dir
                if vim.uv.fs_stat(path .. "/compile_commands.json") then
                    return path
                end
            end
            return nil
        end

        vim.lsp.config("clangd", {
            cmd = {
                "clangd",
                "--background-index",
                "--clang-tidy",
                "--header-insertion=iwyu",
                "--completion-style=detailed",
                "--function-arg-placeholders",
                "--fallback-style=llvm",
            },
            root_markers = {
                ".clangd",
                ".clang-tidy",
                ".clang-format",
                "compile_commands.json",
                "compile_flags.txt",
                "CMakeLists.txt",
                "Makefile",
                "configure.ac",
                "meson.build",
                ".git",
            },
            capabilities = {
                offsetEncoding = { "utf-16" },
            },
            before_init = function(_, config)
                local root = config.root_dir
                if not root then
                    return
                end
                local dir = find_compile_commands_dir(root)
                if dir then
                    config.init_options = config.init_options or {}
                    config.init_options.compilationDatabasePath = dir
                end
            end,
            on_attach = function(_, bufnr)
                vim.keymap.set("n", "<leader>ch", "<cmd>LspClangdSwitchSourceHeader<cr>", {
                    buffer = bufnr,
                    silent = true,
                    desc = "Switch Source/Header (C/C++)",
                })
            end,
        })

        vim.lsp.config("neocmake", {})

        vim.lsp.config("pyright", {
            settings = {
                python = {
                    analysis = {
                        typeCheckingMode = "basic",
                        autoSearchPaths = true,
                        useLibraryCodeForTypes = true,
                    },
                },
            },
        })

        require("mason-lspconfig").setup({
            automatic_enable = {
                exclude = { "stylua" },
            },
        })
    end,
}
