return {
    {
        "mfussenegger/nvim-dap",
        dependencies = {
            -- UI for nvim-dap
            "rcarriga/nvim-dap-ui",
            -- Required dependency for nvim-dap-ui
            "nvim-neotest/nvim-nio",
            -- Bridges mason.nvim with nvim-dap
            "mason-org/mason.nvim",
            "jay-babu/mason-nvim-dap.nvim",
            -- Optional: displays variable values as virtual text
            "theHamsta/nvim-dap-virtual-text",
        },
        keys = {
            { "<leader>db", function() require("dap").toggle_breakpoint() end, desc = "Toggle Breakpoint" },
            { "<leader>dc", function() require("dap").continue() end, desc = "Start / Continue" },
            { "<leader>di", function() require("dap").step_into() end, desc = "Step Into" },
            { "<leader>do", function() require("dap").step_over() end, desc = "Step Over" },
            { "<leader>dO", function() require("dap").step_out() end, desc = "Step Out" },
            { "<leader>dt", function() require("dap").terminate() end, desc = "Terminate" },
            { "<leader>du", function() require("dapui").toggle() end, desc = "Toggle DAP UI" },
        },
        config = function()
            local dap = require("dap")
            local dapui = require("dapui")

            -- 1. Setup Mason first (if not already called elsewhere in your config)
            require("mason").setup()

            -- 2. Setup mason-nvim-dap to auto-install and configure adapters
            require("mason-nvim-dap").setup({
                -- Add the debug adapters you want installed automatically (e.g., "python", "delve", "codelldb")
                ensure_installed = { "python" },
                automatic_installation = true,
                handlers = {
                    function(config)
                        -- All sources with no custom handler get passed to default_setup
                        require("mason-nvim-dap").default_setup(config)
                    end,
                },
            })

            -- 2.1 Setup swift adapter
            dap.adapters.swift = {
                type = "executable",
                command = vim.fn.expand("~/.local/share/swiftly/bin/lldb-dap"),
                name = "lldb",
            }

            -- 3. Setup nvim-dap-ui and optional virtual text
            dapui.setup()
            require("nvim-dap-virtual-text").setup()

            -- 4. Automatically open and close the UI when debugging starts/stops
            dap.listeners.before.attach.dapui_config = function()
                dapui.open()
            end
            dap.listeners.before.launch.dapui_config = function()
                dapui.open()
            end
            dap.listeners.before.event_terminated.dapui_config = function()
                dapui.close()
            end
            dap.listeners.before.event_exited.dapui_config = function()
                dapui.close()
            end
        end,
    },
}

