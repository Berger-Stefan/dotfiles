return {
    {
        "stevearc/conform.nvim",
        event = { "BufReadPost", "BufNewFile" },
        keys = {
            { "<leader>cf", function()
                require("conform").format({ async = true, lsp_format = "fallback" })
            end, mode = { "n", "x" }, desc = "Format" },
        },
        config = function()
            require("conform").setup({
                formatters_by_ft = {
                    lua = { "stylua" },
                    python = { "black" },
                    cpp = { "clang_format" },
                    json = { "prettier" },
                },
                -- Define specific settings for clang-format
                formatters = {
                    clang_format = {
                        prepend_args = { "--style=llvm" },
                    },
                },
                format_on_save = {
                    timeout_ms = 500,
                    lsp_format = "fallback",
                },
            })

        end,
    },
}