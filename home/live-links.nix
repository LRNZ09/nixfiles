# Live links: links from the home folder straight into the nixfiles clone.
# A tool writes back to each of these files, so the write must land in the repo:
#   AGENTS.md: agents save memory lines to it.
#   agents.toml: `dotagents add` writes it.
#   .prototools: `proto pin` writes it.
# Each link names a fixed path, so the clone must be at ~/Developer/LRNZ09/nixfiles.
# An edit in the clone takes effect at once, with no rebuild.
#
# Option sources, all in nix-community/home-manager at release-26.11:
#   home.file.<name>.source: modules/lib/file-type.nix.
#   config.lib.file.mkOutOfStoreSymlink: modules/files.nix.
{ config, ... }:
let
  live = p: config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/Developer/LRNZ09/nixfiles/configs/${p}";
in
{
  home.file = {
    ".claude/AGENTS.md".source = live "agents/AGENTS.md";
    ".pi/agent/AGENTS.md".source = live "agents/AGENTS.md";
    ".agents/agents.toml".source = live "agents/agents.toml";
    ".pi/agent/settings.json".source = live "pi/settings.json";
    ".proto/.prototools".source = live "proto/.prototools";
    ".config/zed/settings.json".source = live "zed/settings.json";
    ".config/codebook/codebook.toml".source = live "codebook/codebook.toml";
  };
}
