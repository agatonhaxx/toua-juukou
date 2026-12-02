# The Neovim configuration, as a nixvim module.
#
# It is used in two places: home-manager imports it through
# `programs.nixvim.imports`, and the flake exposes `lib.mkNvim` for devshells
# and other repos. Both get this base; extras are added by composing modules on
# top of it.
{
  config,
  lib,
  pkgs,
  ...
}:

let
  inherit (lib.nixvim) mkRaw;

  prettierFormatters = {
    "__unkeyed-1" = "prettierd";
    "__unkeyed-2" = "prettier";
    stop_after_first = true;
  };
in
{
  # nixvim's `main` branch is the rolling branch for nixpkgs-unstable, but its
  # release label lags nixpkgs-unstable's. The check compares labels, not
  # compatibility, so the warning is expected here.
  version.enableNixpkgsReleaseCheck = false;

  colorschemes.catppuccin = {
    enable = true;
    settings.flavour = "mocha";
  };

  globals = {
    mapleader = " ";
    maplocalleader = " ";
  };

  clipboard.register = "unnamedplus";

  opts = {
    # UI
    number = true;
    relativenumber = true;
    signcolumn = "yes";
    cursorline = true;
    cursorlineopt = "number";
    termguicolors = true;
    mouse = "a";
    winborder = "single";
    pumborder = "single";
    laststatus = 3;
    showmode = false;
    list = true;
    listchars = {
      tab = "» ";
      trail = "·";
      nbsp = "␣";
    };
    fillchars.eob = " ";
    statusline = "%!v:lua.eek_statusline()";

    # Editing
    undofile = true;
    swapfile = false;
    backup = false;
    updatetime = 250;
    timeoutlen = 400;
    ttimeoutlen = 10;
    expandtab = true;
    shiftwidth = 2;
    tabstop = 2;
    softtabstop = 2;
    autoindent = true;
    smartindent = true;
    formatoptions = "jcrqln";

    # Search and navigation
    ignorecase = true;
    smartcase = true;
    incsearch = true;
    hlsearch = true;
    scrolloff = 4;
    sidescrolloff = 8;
    splitright = true;
    splitbelow = true;
    wrap = false;
    linebreak = true;

    # Completion
    completeopt = [
      "menuone"
      "noselect"
    ];
    pumheight = 12;
  };

  diagnostic.settings = {
    virtual_text.current_line = true;
    signs.severity.min = "WARN";
    underline = true;
    update_in_insert = false;
    severity_sort = true;
    float = {
      border = "single";
      source = true;
    };
    jump.float = false;
  };

  # Executables the launcher needs: telescope's `fd`/`rg`, formatters for
  # conform, and linters for nvim-lint. Conform and nvim-lint do not install
  # these by default.
  extraPackages = with pkgs; [
    # keep-sorted start
    black
    fd
    nixfmt
    prettier
    prettierd
    ripgrep
    ruff
    rustfmt
    shellcheck
    stylua
    # keep-sorted end
  ];

  # Statusline helpers, lazygit and zk wrappers, and the append-only options.
  extraConfigLua = builtins.readFile ./extra.lua;

  keymaps = [
    # Bracket motions on a Swedish keyboard.
    {
      key = "ö";
      action = "[";
      mode = [
        "n"
        "x"
        "o"
      ];
      options.remap = true;
    }
    {
      key = "ä";
      action = "]";
      mode = [
        "n"
        "x"
        "o"
      ];
      options.remap = true;
    }

    # Files and search
    {
      key = "<leader>ff";
      action = "<cmd>Telescope find_files<cr>";
      options.desc = "Find files";
    }
    {
      key = "-";
      action = "<cmd>Oil<cr>";
      options.desc = "Open the parent directory with oil";
    }
    {
      key = "<leader>fg";
      action = "<cmd>Telescope live_grep<cr>";
      options.desc = "Grep project";
    }
    {
      key = "<leader>fw";
      action = "<cmd>Telescope grep_string<cr>";
      options.desc = "Grep word under cursor";
    }
    {
      key = "<leader>fb";
      action = "<cmd>Telescope buffers<cr>";
      options.desc = "Buffers";
    }
    {
      key = "<leader>fo";
      action = "<cmd>Telescope oldfiles<cr>";
      options.desc = "Recent files";
    }
    {
      key = "<leader>fr";
      action = "<cmd>Telescope resume<cr>";
      options.desc = "Resume last picker";
    }
    {
      key = "<leader>fh";
      action = "<cmd>Telescope help_tags<cr>";
      options.desc = "Help tags";
    }
    {
      key = "<leader>fk";
      action = "<cmd>Telescope keymaps<cr>";
      options.desc = "Keymaps";
    }
    {
      key = "<leader>fd";
      action = "<cmd>Telescope diagnostics<cr>";
      options.desc = "Diagnostics";
    }
    {
      key = "<leader>fs";
      action = "<cmd>Telescope lsp_document_symbols<cr>";
      options.desc = "Document symbols";
    }
    {
      key = "<leader>fS";
      action = "<cmd>Telescope lsp_workspace_symbols<cr>";
      options.desc = "Workspace symbols";
    }

    # Buffers
    {
      key = "]b";
      action = "<cmd>bnext<cr>";
      options.desc = "Next buffer";
    }
    {
      key = "[b";
      action = "<cmd>bprevious<cr>";
      options.desc = "Previous buffer";
    }
    {
      key = "<leader>bd";
      action = "<cmd>bdelete<cr>";
      options.desc = "Delete buffer";
    }
    {
      key = "<leader>bn";
      action = "<cmd>new<cr>";
      options.desc = "New buffer";
    }

    # Windows
    {
      key = "<C-h>";
      action = "<cmd>wincmd h<cr>";
      options.desc = "Window left";
    }
    {
      key = "<C-j>";
      action = "<cmd>wincmd j<cr>";
      options.desc = "Window down";
    }
    {
      key = "<C-k>";
      action = "<cmd>wincmd k<cr>";
      options.desc = "Window up";
    }
    {
      key = "<C-l>";
      action = "<cmd>wincmd l<cr>";
      options.desc = "Window right";
    }
    {
      key = "<C-s>";
      action = "<cmd>split<cr>";
      options.desc = "Split horizontal";
    }
    {
      key = "<C-v>";
      action = "<cmd>vsplit<cr>";
      options.desc = "Split vertical";
    }

    # Editing
    {
      key = "Y";
      action = "y$";
      options.desc = "Yank to end of line";
    }
    {
      key = "<Esc>";
      action = "<cmd>nohlsearch<cr>";
      options.desc = "Clear search highlight";
    }

    # Diagnostics
    {
      key = "<leader>ld";
      action = mkRaw "vim.diagnostic.open_float";
      options.desc = "Line diagnostics";
    }
    {
      key = "]d";
      action = mkRaw "function() vim.diagnostic.jump({ count = 1 }) end";
      options.desc = "Next diagnostic";
    }
    {
      key = "[d";
      action = mkRaw "function() vim.diagnostic.jump({ count = -1 }) end";
      options.desc = "Previous diagnostic";
    }

    # Formatting
    {
      key = "<leader>lf";
      mode = [
        "n"
        "v"
      ];
      action = mkRaw ''
        function()
          require("conform").format({ async = true, lsp_format = "fallback" })
        end
      '';
      options.desc = "Format buffer or selection";
    }

    # Git
    {
      key = "]h";
      action = mkRaw "function() require('gitsigns').nav_hunk('next') end";
      options.desc = "Next Git hunk";
    }
    {
      key = "[h";
      action = mkRaw "function() require('gitsigns').nav_hunk('prev') end";
      options.desc = "Previous Git hunk";
    }
    {
      key = "<leader>gp";
      action = "<cmd>Gitsigns preview_hunk<cr>";
      options.desc = "Preview Git hunk";
    }
    {
      key = "<leader>gg";
      action = mkRaw "function() _G.eek_git.open_repository() end";
      options.desc = "Open lazygit for the current repository";
    }
    {
      key = "<leader>gf";
      action = mkRaw "function() _G.eek_git.open_current_file() end";
      options.desc = "Open lazygit for the current file's repository";
    }

    # Notes
    {
      key = "<leader>zn";
      action = mkRaw "function() _G.eek_zk.new() end";
      options.desc = "New note";
    }
    {
      key = "<leader>zo";
      action = mkRaw "function() _G.eek_zk.notes_by_modified() end";
      options.desc = "Notes by modification time";
    }
    {
      key = "<leader>zt";
      action = mkRaw "function() _G.eek_zk.tags() end";
      options.desc = "Note tags";
    }
    {
      key = "<leader>zf";
      action = mkRaw "function() _G.eek_zk.search() end";
      options.desc = "Search notes";
    }
    {
      key = "<leader>zf";
      mode = "x";
      action = mkRaw "function() _G.eek_zk.search_selection() end";
      options.desc = "Search notes for selection";
    }

    # Configuration
    {
      key = "<leader>ec";
      action = mkRaw ''
        function()
          local base = vim.env.NVIM_CONFIG
          if base == nil or base == "" then
            vim.notify("NVIM_CONFIG is not set", vim.log.levels.WARN)
            return
          end
          for _, path in ipairs({ base .. "/default.nix", base .. "/init.lua" }) do
            if vim.uv.fs_stat(path) then
              vim.cmd.edit(vim.fn.fnameescape(path))
              return
            end
          end
          vim.notify("config not found under " .. base, vim.log.levels.WARN)
        end
      '';
      options.desc = "Edit this configuration";
    }
  ];

  lsp = {
    servers = {
      # Capabilities must match the completion client.
      "*".config.capabilities = mkRaw "require('blink.cmp').get_lsp_capabilities()";

      lua_ls = {
        enable = true;
        config.settings.Lua = {
          runtime.version = "LuaJIT";
          diagnostics.globals = [ "vim" ];
          telemetry.enable = false;
          workspace = {
            library = [ (mkRaw "vim.env.VIMRUNTIME") ];
            checkThirdParty = false;
          };
        };
      };

      nil_ls.enable = true;
    };

    keymaps = [
      {
        key = "gd";
        lspBufAction = "definition";
        options.desc = "Go to definition";
      }
      {
        key = "gD";
        lspBufAction = "declaration";
        options.desc = "Go to declaration";
      }
      {
        key = "gr";
        lspBufAction = "references";
        options.desc = "References";
      }
      {
        key = "gi";
        lspBufAction = "implementation";
        options.desc = "Go to implementation";
      }
      {
        key = "K";
        lspBufAction = "hover";
        options.desc = "Hover";
      }
      {
        key = "<leader>lt";
        lspBufAction = "type_definition";
        options.desc = "Type definition";
      }
      {
        key = "<leader>lr";
        lspBufAction = "rename";
        options.desc = "Rename symbol";
      }
      {
        key = "<leader>la";
        lspBufAction = "code_action";
        options.desc = "Code action";
      }
      {
        key = "<leader>ls";
        lspBufAction = "signature_help";
        options.desc = "Signature help";
      }
    ];
  };

  plugins = {
    blink-cmp = {
      enable = true;
      settings = {
        keymap.preset = "default";
        appearance.nerd_font_variant = "mono";
        completion = {
          documentation = {
            auto_show = true;
            auto_show_delay_ms = 300;
          };
          ghost_text.enabled = true;
          menu.border = "single";
        };
        sources.default = [
          "lsp"
          "path"
          "snippets"
          "buffer"
        ];
      };
    };

    conform-nvim = {
      enable = true;
      settings = {
        formatters_by_ft = {
          lua = [ "stylua" ];
          nix = [ "nixfmt" ];
          python = [ "black" ];
          rust = [ "rustfmt" ];
          javascript = prettierFormatters;
          javascriptreact = prettierFormatters;
          typescript = prettierFormatters;
          typescriptreact = prettierFormatters;
          json = prettierFormatters;
          jsonc = prettierFormatters;
          yaml = prettierFormatters;
          markdown = prettierFormatters;
          html = prettierFormatters;
          css = prettierFormatters;
          scss = prettierFormatters;
        };
        format_on_save = ''
          function(bufnr)
            if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
              return nil
            end
            return { timeout_ms = 500, lsp_format = "fallback" }
          end
        '';
        notify_on_error = true;
      };
    };

    lint = {
      enable = true;
      lintersByFt = {
        bash = [ "shellcheck" ];
        python = [ "ruff" ];
        sh = [ "shellcheck" ];
      };
      autoCmd.event = [
        "BufReadPost"
        "BufWritePost"
        "FileType"
        "InsertLeave"
      ];
    };

    telescope = {
      enable = true;
      settings = {
        defaults = {
          prompt_prefix = "  ";
          selection_caret = "  ";
          path_display = [ "smart" ];
          mappings = {
            i = {
              "<C-j>" = mkRaw "require('telescope.actions').move_selection_next";
              "<C-k>" = mkRaw "require('telescope.actions').move_selection_previous";
              "<Esc>" = mkRaw "require('telescope.actions').close";
            };
            n.q = mkRaw "require('telescope.actions').close";
          };
          file_ignore_patterns = [
            "^%.git/"
            "node_modules/"
            "^result"
          ];
        };
        pickers = {
          find_files.hidden = true;
          buffers.sort_lastused = true;
        };
      };
    };

    # One tab per buffer at the top. Hidden when only one buffer is open.
    bufferline = {
      enable = true;
      settings.options = {
        mode = "buffers";
        always_show_bufferline = false;
        show_close_icon = false;
        show_buffer_close_icons = true;
        diagnostics = "nvim_lsp";
      };
    };

    oil = {
      enable = true;
      settings = {
        default_file_explorer = true;
        columns = [ "icon" ];
        view_options.show_hidden = true;
        skip_confirm_for_simple_edits = true;
      };
    };

    which-key = {
      enable = true;
      settings = {
        delay = 300;
        win.border = "single";
        spec = [
          {
            __unkeyed-1 = "<leader>f";
            group = "Find";
          }
          {
            __unkeyed-1 = "<leader>b";
            group = "Buffers";
          }
          {
            __unkeyed-1 = "<leader>l";
            group = "LSP";
          }
          {
            __unkeyed-1 = "<leader>g";
            group = "Git";
          }
          {
            __unkeyed-1 = "<leader>z";
            group = "Notes";
          }
        ];
      };
    };

    indent-blankline = {
      enable = true;
      settings = {
        indent.char = "│";
        scope = {
          show_start = false;
          show_end = false;
          show_exact_scope = true;
        };
        exclude = {
          buftypes = [
            "terminal"
            "quickfix"
            "nofile"
          ];
          filetypes = [
            "help"
            "lspinfo"
            "checkhealth"
            "TelescopePrompt"
            "oil"
          ];
        };
      };
    };

    # Rainbow delimiters needs Tree-sitter parsers. Only the grammars below are
    # installed; the default would be every grammar nvim-treesitter builds.
    treesitter = {
      enable = true;
      highlight.enable = true;
      grammarPackages = with config.plugins.treesitter.package.builtGrammars; [
        bash
        css
        html
        javascript
        json
        lua
        markdown
        markdown_inline
        nix
        python
        rust
        toml
        tsx
        typescript
        vim
        vimdoc
        yaml
      ];
    };

    rainbow-delimiters.enable = true;

    gitsigns.enable = true;
    lazygit.enable = true;

    zk = {
      enable = true;
      settings = {
        picker = "telescope";
        lsp = {
          config = {
            cmd = [
              "zk"
              "lsp"
            ];
            name = "zk";
            filetypes = [ "markdown" ];
            root_dir = mkRaw ''
              function(bufnr, on_dir)
                local root = require("zk.util").notebook_root(vim.api.nvim_buf_get_name(bufnr))
                if root then
                  on_dir(root)
                end
              end
            '';
          };
          auto_attach.enabled = true;
        };
      };
    };

    # Provides the `lsp/*.lua` defaults that `vim.lsp.config` resolves.
    lspconfig.enable = true;
  };

  # Notebook-local mappings, loaded only for Markdown files inside a zk
  # notebook (the file itself checks for that).
  extraFiles."after/ftplugin/markdown.lua".source = ./after/ftplugin/markdown.lua;
}
