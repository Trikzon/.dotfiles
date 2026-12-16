# Neovim, configured through NixVim.
{ pkgs, ... }: {
  programs.nixvim = {
    enable = true;
    defaultEditor = true;

    # NixVim enables these by default, but only old remote plugins need them.
    withRuby = false;
    withPython3 = false;

    globals.mapleader = " ";

    opts = {
      number = true;
      relativenumber = true;
      ignorecase = true;
      smartcase = true;
      undofile = true;
      signcolumn = "yes";
      splitright = true;
      splitbelow = true;
      scrolloff = 8;
      tabstop = 4;
      # 0 makes indent commands like >> follow tabstop.
      shiftwidth = 0;
    };

    # Shares the system clipboard: wl-clipboard on Wayland, pbcopy on macOS.
    clipboard.register = "unnamedplus";

    # Installs every grammar from Nix (about 250 MiB), so no language needs
    # adding by hand and nothing compiles at runtime.
    plugins.treesitter = {
      enable = true;
      highlight.enable = true;
    };

    plugins.telescope = {
      enable = true;
      keymaps = {
        "<leader>ff" = "find_files";
        "<leader>fg" = "live_grep";
        "<leader>fb" = "buffers";
        "<leader>fh" = "help_tags";
      };
    };

    # Default configs (command, file types, root markers) for language servers.
    plugins.lspconfig.enable = true;

    lsp.servers = {
      # Adds about 650 MiB to the closure, mostly LLVM.
      nixd.enable = true;
      bashls.enable = true;
      jsonls.enable = true;
      yamlls.enable = true;
      tombi.enable = true;
      # Covers Dockerfile, Compose, and Bake files in one server.
      docker_language_server.enable = true;

      # Tied to a project's toolchain, so a version from the project's dev shell
      # takes precedence over these (packageFallback puts them last on PATH).
      basedpyright = {
        enable = true;
        packageFallback = true;
      };
      ruff = {
        enable = true;
        packageFallback = true;
      };
      vtsls = {
        enable = true;
        packageFallback = true;
      };
      ols = {
        enable = true;
        packageFallback = true;
      };
      jdtls = {
        enable = true;
        packageFallback = true;
      };
    };

    # Neovim 0.11 stopped showing diagnostic messages at the end of the line by
    # default, leaving only signs and underlines.
    diagnostic.settings.virtual_text = true;

    plugins.blink-cmp.enable = true;

    plugins.conform-nvim = {
      enable = true;
      settings = {
        # nixfmt matches `nix fmt`. ruff is already on PATH as the LSP's
        # fallback, so a project's own ruff takes precedence. prettier only runs
        # from a project's node_modules; elsewhere the language server formats.
        # eslint_d fixes first, using the project's own eslint, then prettier formats.
        formatters_by_ft = {
          nix = [ "nixfmt" ];
          sh = [ "shfmt" ];
          python = [
            "ruff_format"
            "ruff_organize_imports"
          ];
          javascript = [
            "eslint_d"
            "prettier"
          ];
          javascriptreact = [
            "eslint_d"
            "prettier"
          ];
          typescript = [
            "eslint_d"
            "prettier"
          ];
          typescriptreact = [
            "eslint_d"
            "prettier"
          ];
          css = [ "prettier" ];
          json = [ "prettier" ];
        };
        # eslint_d fails without a config, which would also skip prettier.
        formatters.eslint_d.condition.__raw = ''
          function(_, ctx)
            return vim.fs.find({
              "eslint.config.js", "eslint.config.mjs", "eslint.config.cjs",
              "eslint.config.ts", "eslint.config.mts", "eslint.config.cts",
              ".eslintrc", ".eslintrc.js", ".eslintrc.cjs", ".eslintrc.json",
              ".eslintrc.yaml", ".eslintrc.yml",
            }, { path = ctx.dirname, upward = true })[1] ~= nil
          end
        '';
        # Without a formatter above, saving formats through the language server.
        format_on_save = {
          timeout_ms = 500;
          lsp_format = "fallback";
        };
      };
    };

    # Formats on request through the language server where no formatter is set.
    keymaps = [
      {
        mode = "n";
        key = "<leader>cf";
        action.__raw = "function() require('conform').format({ lsp_format = 'fallback' }) end";
        options.desc = "Format buffer";
      }
      # Replaces Vim's text-search `gd`, which doesn't follow imports.
      {
        mode = "n";
        key = "gd";
        action.__raw = "vim.lsp.buf.definition";
        options.desc = "Go to definition";
      }
      # Oil's suggested binding; replaces a rarely used motion.
      {
        mode = "n";
        key = "-";
        action = "<cmd>Oil<cr>";
        options.desc = "Open parent directory";
      }
    ];

    plugins.oil.enable = true;

    # Only the schema catalog is bundled: jsonls and yamlls still download the
    # schemas themselves, so validation needs network access.
    plugins.schemastore.enable = true;

    # Starts rust-analyzer itself and adds :RustLsp commands, so rust_analyzer
    # must not also be enabled in lsp.servers.
    plugins.rustaceanvim.enable = true;
    dependencies.rust-analyzer.packageFallback = true;

    # Neovim detects Compose files as plain yaml, but docker_language_server
    # only attaches to yaml.docker-compose.
    filetype.filename = {
      "compose.yaml" = "yaml.docker-compose";
      "compose.yml" = "yaml.docker-compose";
      "docker-compose.yaml" = "yaml.docker-compose";
      "docker-compose.yml" = "yaml.docker-compose";
    };

    # Neovim sets 'background' from the terminal, so this follows kitty's
    # light/dark theme. `style` must match kitty's dark theme (default.nix).
    colorschemes.tokyonight = {
      enable = true;
      settings = {
        style = "night";
        light_style = "day";
      };
    };

    plugins.gitsigns.enable = true;
    # git is already installed by Home Manager (git.nix); without this, nvim
    # would put a second copy first on its PATH.
    dependencies.git.enable = false;

    plugins.which-key.enable = true;

    plugins.lualine.enable = true;

    # File icons for Telescope; enabling it automatically is deprecated.
    plugins.web-devicons.enable = true;

    # On nvim's PATH only, not system-wide. ripgrep and fd are for Telescope,
    # nixfmt, shfmt and eslint_d for conform.
    extraPackages = with pkgs; [
      ripgrep
      fd
      nixfmt
      shfmt
      eslint_d
    ];
  };
}
