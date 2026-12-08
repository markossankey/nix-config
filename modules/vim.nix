{ lib, pkgs, ... }:

{
  programs.vim = {
    enable = true;
    packageConfigurable = pkgs.vim;
    plugins = [ pkgs.vimPlugins.vim-lsp ];

    settings = {
      number = true;
      relativenumber = true;

      ignorecase = true;
      smartcase = true;

      expandtab = true;
      tabstop = 2;
      shiftwidth = 2;
    };

    extraConfig = ''
      set nocompatible
      syntax enable
      filetype plugin indent on

      " Display and navigation
      set showcmd
      set laststatus=2
      set scrolloff=4
      set splitbelow splitright

      set incsearch hlsearch
      set softtabstop=-1 autoindent

      augroup tsx_highlighting
        autocmd!
        autocmd BufRead,BufNewFile *.tsx setfiletype typescriptreact
        autocmd Syntax typescriptreact highlight! link tsxIntrinsicTagName Function
      augroup END

      function! s:nix_lsp_buffer() abort
        if &filetype !=# 'nix'
          return
        endif
        setlocal omnifunc=lsp#complete
        nmap <buffer> gd <plug>(lsp-definition)
        nmap <buffer> K <plug>(lsp-hover)
        nmap <buffer> gr <plug>(lsp-references)
      endfunction

      augroup nix_lsp
        autocmd!
        autocmd User lsp_setup call lsp#register_server({
              \ 'name': 'nil',
              \ 'cmd': {server_info -> ['${lib.getExe pkgs.nil}']},
              \ 'allowlist': ['nix'],
              \ })
        autocmd User lsp_buffer_enabled call s:nix_lsp_buffer()
      augroup END
    '';
  };
}
