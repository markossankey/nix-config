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

      function! s:vite_autosave() abort
        if !&modified || !&modifiable || &readonly || &buftype !=# ""
          return
        endif
        let l:file = expand('%:p')
        if l:file !~# '\.\%(tsx\?\|jsx\?\|css\|html\)$' || !filereadable(l:file)
          return
        endif

        " Only write existing files inside a Vite project.
        let l:search = escape(fnamemodify(l:file, ':h'), ' ,;') . ';'
        for l:ext in ['ts', 'js', 'mts', 'mjs', 'cts', 'cjs']
          if !empty(findfile('vite.config.' . l:ext, l:search))
            silent update
            return
          endif
        endfor
      endfunction

      augroup vite_autosave
        autocmd!
        autocmd InsertLeave,CursorHold,FocusLost * call s:vite_autosave()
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
