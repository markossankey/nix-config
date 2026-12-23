{ pkgs, ... }:

{
  programs.neovim = {
    enable = true;
    extraPackages = with pkgs; [
      typescript-language-server
      prettier
      nil
      ripgrep
    ];
    plugins = with pkgs.vimPlugins; [
      nvim-lspconfig
      conform-nvim
      telescope-nvim
      (nvim-treesitter.withPlugins (p: [
        p.javascript
        p.typescript
        p.tsx
      ]))
    ];

    initLua = ''
      vim.opt.number = true
      vim.opt.relativenumber = true
      vim.opt.ignorecase = true
      vim.opt.smartcase = true
      vim.opt.scrolloff = 4
      vim.opt.splitbelow = true
      vim.opt.splitright = true
      vim.opt.completeopt = { "menu", "menuone", "noselect" }

      local function project_search(picker)
        return function()
          local root = vim.fs.root(0, ".git") or vim.uv.cwd()
          require("telescope.builtin")[picker]({ cwd = root })
        end
      end
      vim.keymap.set("n", "<C-p>", project_search("find_files"), { desc = "Find project files" })
      vim.keymap.set("n", ",g", project_search("live_grep"), { desc = "Search project text" })

      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("WebEditing", { clear = true }),
        pattern = { "javascript", "javascriptreact", "typescript", "typescriptreact", "json", "jsonc" },
        callback = function(args)
          local opt = vim.bo[args.buf]
          opt.expandtab = true
          opt.tabstop = 2
          opt.shiftwidth = 2
          opt.softtabstop = -1

          if args.match ~= "json" and args.match ~= "jsonc" then
            vim.treesitter.start(args.buf)
          end

          vim.keymap.set("n", ",f", function()
            require("conform").format({ bufnr = args.buf, async = true })
          end, { buffer = args.buf, desc = "Format with Prettier" })
        end,
      })

      require("conform").setup({
        formatters_by_ft = {
          javascript = { "prettier" },
          javascriptreact = { "prettier" },
          typescript = { "prettier" },
          typescriptreact = { "prettier" },
          json = { "prettier" },
          jsonc = { "prettier" },
        },
      })

      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("EditorLsp", { clear = true }),
        callback = function(args)
          local client = vim.lsp.get_client_by_id(args.data.client_id)
          if client and client:supports_method("textDocument/completion", args.buf) then
            vim.lsp.completion.enable(true, client.id, args.buf, { autotrigger = true })
            vim.keymap.set("i", "<C-Space>", vim.lsp.completion.get,
              { buffer = args.buf, desc = "LSP completion" })
          end
          vim.keymap.set("n", "gd", vim.lsp.buf.definition,
            { buffer = args.buf, desc = "Go to definition" })
        end,
      })

      vim.diagnostic.config({ virtual_text = true })
      vim.lsp.enable({ "ts_ls", "nil_ls" })
    '';
  };
}
