return {
  cmd = { "rust-analyzer" },
  settings = {
    ["rust-analyzer"] = {
      files = { watcher = "server" },
      cargo = { targetDir = true },
      check = { command = "clippy" },
      inlayHints = {
        bindingModeHints = { enable = true },
        closureCaptureHints = { enable = true },
        closureReturnTypeHints = { enable = "always" },
        maxLength = 100,
      },
      rustc = { source = "discover" },
    },
  },
  root_markers = { { "Cargo.toml" }, ".git" },
}
