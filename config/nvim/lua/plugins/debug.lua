return {
  "rcarriga/nvim-dap-ui",
  dependencies = {
    "mfussenegger/nvim-dap",
    "nvim-neotest/nvim-nio",
  },
  config = function()
    local dap = require("dap")
    local dapUtils = require("dap.utils")
    local dapui = require("dapui")

    local function pick_process()
      dapUtils.pick_process({
        filter = function(process)
          return process.name:find("inspect") and process.name:find("node")
        end,
      })
    end

    local function k(key, command, description)
      vim.keymap.set("n", key, command, { desc = description })
    end

    local function addBreakPointCondition()
      dap.set_breakpoint(vim.fn.input("Breakpoint condition: "))
    end

    -- Set keymaps to control the debugger
    k("<leader>dh", dap.continue, "Continue")
    k("<leader>dj", dap.step_into, "Step Into")
    k("<leader>dk", dap.step_out, "Step Out")
    k("<leader>dl", dap.step_over, "Step Over")
    k("<leader>du", dapui.toggle, "Dap UI")
    k("<leader>de", dapui.eval, "Evaluate")

    k("<leader>dd", "<CMD>DapNew Attach<CR>", "Debug")
    k("<leader>db", "<CMD>DapToggleBreakpoint<CR>", "Toggle Breakpoint")
    k("<leader>dB", addBreakPointCondition, "Set Conditional Breakpoint")

    dap.adapters["pwa-node"] = {
      type = "server",
      host = "localhost",
      port = "${port}",
      executable = {
        command = "node",
        -- 💀 Make sure to update this path to point to your installation
        args = {
          vim.fn.resolve(vim.fn.stdpath("data") .. "/vscode-js-debug/dist/src/dapDebugServer.js"),
          "${port}",
        },
      },
    }
    local attachAdapter = {
      type = "pwa-node",
      request = "attach",
      name = "Attach",
      processId = pick_process,
      cwd = "${workspaceFolder}",
    }

    local lauchAdapter = {
      type = "pwa-node",
      request = "launch",
      name = "Launch",
      program = "${file}",
      cwd = "${workspaceFolder}",
    }

    for _, language in ipairs({ "typescript", "javascript" }) do
      dap.configurations[language] = { attachAdapter, lauchAdapter }
    end

    dap.configurations["oil"] = { attachAdapter }

    dapui.setup()

    dap.listeners.after.event_initialized["dapui_config"] = function()
      dapui.open({})
    end
    dap.listeners.before.event_terminated["dapui_config"] = function()
      dapui.close({})
    end
    dap.listeners.before.event_exited["dapui_config"] = function()
      dapui.close({})
    end
  end,
}
