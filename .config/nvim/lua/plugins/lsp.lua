return {
	{
		"neovim/nvim-lspconfig",
		event = { "BufReadPre", "BufNewFile" },
		dependencies = {
			"williamboman/mason.nvim",
			"williamboman/mason-lspconfig.nvim",
			"hrsh7th/cmp-nvim-lsp",
		},
		config = function()
			-- Mason
			require("mason").setup()
			for _, server in ipairs({ "basedpyright", "pyright" }) do
				vim.lsp.config(server, { before_init = require("user.python_env").before_init })
			end
			vim.lsp.config("basedpyright", {
				settings = { basedpyright = { analysis = { typeCheckingMode = "standard" } } },
			})
			require("mason-lspconfig").setup()

			-- Capabilities
			local capabilities = vim.lsp.protocol.make_client_capabilities()
			capabilities = require("cmp_nvim_lsp").default_capabilities(capabilities)

			vim.lsp.config("*", { capabilities = capabilities })

			-- Clangd configuration for C++ (force C++23 when no compile_commands.json)
			vim.lsp.config("clangd", {
				capabilities = capabilities,
				cmd = {
					"clangd",
					"--clang-tidy",
					"--header-insertion=iwyu",
				},
				init_options = {
					clangdFileStatus = true,
					usePlaceholders = true,
					completeUnimplementedMethods = true,
					semanticTokens = true,
					fallbackFlags = { "-std=c++23" },
				},
			})


		end,
	},
}
