local specs = {}

-- Add other plugins
table.insert(specs, { "nvim-lua/plenary.nvim", lazy = true })

-- Telescope
table.insert(specs, {
	"nvim-telescope/telescope.nvim",
	dependencies = { "nvim-lua/plenary.nvim" },
	cmd = "Telescope",
	keys = {
		{ "<leader>ff", function() require("telescope.builtin").find_files() end, desc = "Find files" },
		{ "<leader>fg", function() require("telescope.builtin").live_grep() end, desc = "Search text" },
		{ "<leader>fb", function() require("telescope.builtin").buffers() end, desc = "Buffers" },
		{ "<leader>fh", function() require("telescope.builtin").help_tags() end, desc = "Help" },
		{ "<leader>fm", function() require("telescope.builtin").marks() end, desc = "Marks" },
		{ "<leader>fo", function() require("telescope.builtin").oldfiles() end, desc = "Recent files" },
		{ "<leader>fz", function() require("telescope.builtin").current_buffer_fuzzy_find() end, desc = "Search current buffer" },
		{ "<leader>gc", function() require("telescope.builtin").git_commits() end, desc = "Git commits" },
		{ "<leader>gt", function() require("telescope.builtin").git_status() end, desc = "Git status" },
		{ "<leader>fa", function() require("telescope.builtin").find_files({ follow = true, no_ignore = true, hidden = true }) end, desc = "Find all files" },
	},
})

-- Monokai Pro colorscheme
table.insert(specs, {
	"loctvl842/monokai-pro.nvim",
	lazy = false,
	priority = 1000,
	config = function()
		require("monokai-pro").setup()
		vim.cmd([[colorscheme monokai-pro]])
	end,
})

-- Autopairs
table.insert(specs, {
	"windwp/nvim-autopairs",
	event = "InsertEnter",
	dependencies = { "hrsh7th/nvim-cmp" },
	opts = {
		fast_wrap = {},
		disable_filetype = { "TelescopePrompt", "vim" },
	},
	config = function(_, opts)
		require("nvim-autopairs").setup(opts)

		-- setup cmp for autopairs
		local cmp_autopairs = require("nvim-autopairs.completion.cmp")
		require("cmp").event:on("confirm_done", cmp_autopairs.on_confirm_done())
	end,
})

-- NvimTree file manager
table.insert(specs, {
	"nvim-tree/nvim-tree.lua",
	cmd = { "NvimTreeToggle", "NvimTreeFocus" },
	dependencies = { "nvim-tree/nvim-web-devicons" },
	config = function()
		require("nvim-tree").setup()
	end,
})

-- Treesitter
table.insert(specs, {
	"nvim-treesitter/nvim-treesitter",
	lazy = false,
	build = ":TSUpdate",
})

-- Leap
table.insert(specs, {
	"ggandor/leap.nvim",
	keys = {
		{ "s", "<Plug>(leap-forward)", mode = { "n", "x" }, desc = "Leap forward" },
		{ "S", "<Plug>(leap-backward)", mode = { "n", "x" }, desc = "Leap backward" },
	},
})

-- Gitsigns
table.insert(specs, {
	"lewis6991/gitsigns.nvim",
	event = { "BufReadPre", "BufNewFile" },
	config = function()
		require("gitsigns").setup()
	end,
})

-- Lualine
table.insert(specs, {
	"nvim-lualine/lualine.nvim",
	event = "VeryLazy",
	dependencies = { "nvim-tree/nvim-web-devicons" },
	config = function()
		require("lualine").setup()
	end,
})

-- Tmux integration
table.insert(specs, {
	"aserowy/tmux.nvim",
	event = "VeryLazy",
	config = function()
		require("tmux").setup()
	end,
})

-- Which-key
table.insert(specs, {
	"folke/which-key.nvim",
	event = "VeryLazy",
	init = function()
		vim.o.timeout = true
		vim.o.timeoutlen = 700
	end,
	config = function()
		require("which-key").setup({ delay = 200, sort = { "alphanum" } })
		require("which-key").add({
			{ "<leader>c", group = "Code", icon = { icon = "󰅩", color = "cyan" }, mode = { "n", "x" } },
			{ "<leader>d", group = "Debug", icon = { icon = "", color = "red" } },
			{ "<leader>f", group = "Find", icon = { icon = "", color = "blue" } },
			{ "<leader>g", group = "Git", icon = { icon = "", color = "orange" } },
			{ "<leader>j", group = "Python REPL", icon = { icon = "", color = "yellow" }, mode = { "n", "x" } },
			{ "<leader>r", group = "Run", icon = { icon = "", color = "green" } },
			{ "<leader>x", group = "Diagnostics", icon = { icon = "", color = "purple" } },
		})
	end,
})

return specs
