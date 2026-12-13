-- Prefer the local Eclipse release when Mason's snapshot is unavailable.
local local_jdtls = vim.fn.stdpath("data") .. "/jdtls/bin/jdtls"
local use_local_jdtls = vim.fn.executable(local_jdtls) == 1

return {
  {
    "folke/noice.nvim",
    optional = true,
    opts = function(_, opts)
      opts.routes = opts.routes or {}
      table.insert(opts.routes, 1, {
        filter = {
          event = "lsp",
          kind = "progress",
          cond = function(message)
            return vim.tbl_get(message.opts, "progress", "client") == "jdtls"
          end,
        },
        opts = { skip = true },
      })
    end,
  },
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        jdtls = { mason = not use_local_jdtls },
      },
    },
  },
  {
    "mfussenegger/nvim-jdtls",
    opts = function(_, opts)
      if use_local_jdtls then
        opts.cmd = { local_jdtls }
      end

      -- The macOS Java launcher can't see a keg-only Homebrew JDK.
      local java = vim.fn.exepath("java")
      if vim.fn.has("mac") == 1 and not vim.env.JAVA_HOME and (java == "" or java == "/usr/bin/java") then
        local brew_prefix = vim.env.HOMEBREW_PREFIX
          or (vim.uv.os_uname().machine == "arm64" and "/opt/homebrew" or "/usr/local")
        local java_home = brew_prefix .. "/opt/openjdk@25/libexec/openjdk.jdk/Contents/Home"
        if vim.fn.executable(java_home .. "/bin/java") == 1 then
          opts.jdtls = { cmd_env = { JAVA_HOME = java_home } }
        end
      end
    end,
  },
}
