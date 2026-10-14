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
