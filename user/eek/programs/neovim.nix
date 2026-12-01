{
  inputs,
  lib,
  config,
  ...
}:
{
  imports = [
    inputs.nixvim.homeModules.nixvim
  ];

  programs.nixvim = {
    enable = lib.mkDefault config.toua.programs.neovim.enable;

    # The configuration is injected through VIMINIT and the default config
    # directory is kept off the runtimepath, so stray files in `~/.config/nvim`
    # cannot load.
    wrapRc = true;
    impureRtp = false;

    # Keep data, state, and undo separate from a plain Neovim installation.
    env.NVIM_APPNAME = "nvim-eek";

    imports = [ ../nvim ];
  };
}
