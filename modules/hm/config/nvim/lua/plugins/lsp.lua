-- One TypeScript client per repository.
--
-- LazyVim resolves each server's root from the nearest root marker, so a nested
-- `package.json` (a repo's `tests/package.json`) spawns a second vtsls rooted at
-- that subdirectory beside the repo-rooted one. Both then serve the same buffers:
-- doubled analysis cost, and every diagnostic reported twice by workspace-wide
-- views. Pinning the root to the git checkout keeps exactly one client.
-- `root_markers` alone is not enough here: lspconfig/LazyVim set `root_dir`, and
-- that wins over markers.
return {
  "neovim/nvim-lspconfig",
  init = function()
    if vim.g.__unused_binding_hint_filter then
      return
    end
    vim.g.__unused_binding_hint_filter = true

    local function is_unused_hint(diagnostic)
      if diagnostic.severity ~= vim.diagnostic.severity.HINT then
        return false
      end
      local message = diagnostic.message or ""
      return message:match("is unused") ~= nil or message:match("is not accessed") ~= nil
    end

    local function filter(diagnostics)
      return vim.tbl_filter(function(diagnostic)
        return not is_unused_hint(diagnostic)
      end, diagnostics)
    end

    local publish = vim.lsp.handlers["textDocument/publishDiagnostics"]
      or vim.lsp.diagnostic.on_publish_diagnostics
    if publish then
      vim.lsp.handlers["textDocument/publishDiagnostics"] = function(err, params, ctx)
        if params and params.diagnostics then
          params = vim.tbl_extend("force", {}, params)
          params.diagnostics = filter(params.diagnostics)
        end
        return publish(err, params, ctx)
      end
    end

    local pull = vim.lsp.handlers["textDocument/diagnostic"]
      or vim.lsp.diagnostic.on_diagnostic
    if pull then
      vim.lsp.handlers["textDocument/diagnostic"] = function(err, result, ctx)
        if result and result.items then
          result = vim.tbl_extend("force", {}, result)
          result.items = filter(result.items)
        end
        return pull(err, result, ctx)
      end
    end
  end,
  opts = {
    servers = {
      -- Watch for files created outside a buffer (a new module, a checkout, an
      -- agent writing to disk). Nvim only watches for a server that dynamically
      -- registers workspace/didChangeWatchedFiles, and it only honours that
      -- registration when the client advertises dynamicRegistration - nvim's own
      -- default is false. Without it a module created after the server started is
      -- never added to its program, so the importing file keeps reporting
      -- "cannot resolve imported module" until :LspRestart. The watcher also needs
      -- inotifywait on PATH: without it nvim falls back to the polling watcher,
      -- which reports a created file as "changed", and pyright/ty ignore that too.
      ["*"] = {
        capabilities = {
          workspace = {
            didChangeWatchedFiles = { dynamicRegistration = true, relativePatternSupport = true },
          },
        },
      },
      vtsls = {
        root_dir = function(source, on_dir)
          local dir = vim.fs.root(source, { ".git" })
          if on_dir then
            on_dir(dir)
            return nil
          end
          return dir
        end,
      },
    },
  },
}
