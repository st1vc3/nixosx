{ config, pkgs, ... }:

let
  dotfiles = "${config.home.homeDirectory}/.dotfiles";
  liveLink = path: config.lib.file.mkOutOfStoreSymlink "${dotfiles}/${path}";
in
{
  # Language servers for home/.config/nvim/lua/lsp.lua. Declared here rather
  # than brewed so flake.lock pins them, and resolved from PATH by the Lua
  # config so it stays portable.
  home.packages = [
    pkgs.bash-language-server
    pkgs.lua-language-server
    pkgs.nil
  ];

  home.file.".config/nvim".source = liveLink "home/.config/nvim";

  home.file.".config/herdr/config.toml".source = liveLink "home/.config/herdr/config.toml";

  # ~/.claude/settings.json and ~/.claude/CLAUDE.md are owned by the C14UD3
  # repo, whose install links them and whose backup writes settings.json.
  # Declaring them here too makes home-manager refuse to clobber those links
  # and aborts the whole activation.

  home.file.".codex/AGENTS.md".source = liveLink "home/AGENTS.md";

  home.file.".config/opencode/AGENTS.md".source = liveLink "home/AGENTS.md";
}
