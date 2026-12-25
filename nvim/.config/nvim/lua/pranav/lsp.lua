-- Use cmp-nvim-lsp capabilities to enable completion
local capabilities = {}
local has_cmp, cmp_nvim_lsp = pcall(require, "cmp_nvim_lsp")
if has_cmp then
    capabilities = cmp_nvim_lsp.default_capabilities()
end

-- setup sourcekit-lsp
vim.lsp.config('sourcekit', {
    cmd = { "sourcekit-lsp" },

    filetypes = { "swift", "objc", "objcpp" },

    -- Recommended capability for SourceKit-LSP to detect file changes
    capabilities = vim.tbl_deep_extend("force", capabilities, {
        workspace = {
            didChangeWatchedFiles = {
                dynamicRegistration = true,
            },
        },
    }),

})

vim.lsp.enable('sourcekit')

-- setup copilot lsp
vim.lsp.config('copilot', {
    settings = {
        telemetry = {
            -- change telemetry to on
            telemetryLevel = 'off',
        },
    },
})

vim.lsp.enable('copilot')

-- setup clangd
vim.lsp.config('clangd', {
    filetypes = {"c", "cpp", "cuda" },
    capabilities = capabilities,
})

vim.api.nvim_create_autocmd('LspAttach', {
    desc = "LSP Keybinds",
    callback = function(args)
            vim.keymap.set("n", "K", vim.lsp.buf.hover, { desc = "LSP Hover Info" })
            vim.keymap.set("n", "gd", vim.lsp.buf.definition, { desc = "LSP go to definition" })
            vim.keymap.set("n", "gD", vim.lsp.buf.declaration, { desc = "LSP go to declaration" })
            vim.keymap.set("n", "gra", vim.lsp.buf.code_action, { desc = "LSP list code actions" })
            vim.keymap.set("n", "gri", vim.lsp.buf.implementation, { desc = "LSP go to implementation" })
            vim.keymap.set("n", "grr", vim.lsp.buf.references, { desc = "LSP list references" })
            vim.keymap.set("n", "grs", vim.lsp.buf.signature_help, { desc = "LSP signature help" })
            vim.keymap.set("n", "grn", vim.lsp.buf.rename, { desc = "LSP rename" })
            vim.keymap.set("n", "[d", vim.diagnostic.goto_prev, { desc = "Go to previous diagnostic" })
            vim.keymap.set("n", "]d", vim.diagnostic.goto_next, { desc = "Go to next diagnostic" })
    end,
})


-- setup options for zig

vim.lsp.enable('zls')

-- disable format-on-save from ziglang/zig.nvim
vim.g.zig_fmt_autosave = 0

-- Formatting with ZSL matches `zig fmt`
vim.api.nvim_create_autocmd('BufWritePre',{
  pattern = {"*.zig", "*.zon"},
  callback = function(ev)
        vim.lsp.buf.format()
  end
})

-- setup ocaml
vim.filetype.add({
  extension = {
    re = 'reason',
    rei = 'reason',
  },
})

vim.lsp.config('ocamllsp', {
  cmd = { 'ocamllsp' },
  filetypes = {
    'ocaml',
    'dune',
    'reason'
  },
  root_markers = {
    { 'dune-project', 'dune-workspace' },
    { "*.opam", "esy.json", "package.json" },
    '.git'
  },
  settings = {},
})

vim.lsp.enable('ocamllsp')

local opam_prefix = vim.env.OPAM_SWITCH_PREFIX
if not opam_prefix or opam_prefix == "" then
  opam_prefix = vim.trim(vim.fn.system("opam var prefix 2>/dev/null"))
end

if vim.v.shell_error == 0 and opam_prefix ~= "" then
  local ocp_indent_vim = opam_prefix .. "/share/ocp-indent/vim"
  if vim.fn.isdirectory(ocp_indent_vim) == 1 then
    vim.opt.rtp:prepend(ocp_indent_vim)
  end
end
