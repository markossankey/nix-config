{ pkgs, ... }:

{
  programs.vim = {
    enable = true;
    package = pkgs.vim.customize {
      name = "vim";
      vimrcConfig.customRC = ''
        set nocompatible
        syntax enable
        filetype plugin indent on

        " Display and navigation
        set number
        set showcmd
        set laststatus=2
        set scrolloff=4
        set splitbelow splitright

        " Search is case-insensitive unless the pattern contains uppercase.
        set incsearch hlsearch ignorecase smartcase

        " Default to two-space indentation; filetypes can override it.
        set expandtab tabstop=2 shiftwidth=2 softtabstop=-1
        set autoindent
      '';
    };
  };
}
