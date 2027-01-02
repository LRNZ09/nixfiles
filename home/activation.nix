# Activation steps that run on each switch, after home-manager links the new files:
#   lefthook: `lefthook install` in the nixfiles clone, so the clone runs the hooks of lefthook.yml.
#   dotagents-guard: stops the switch when ~/.agents/agents.toml has no target. Without it, dotagents
#     would write a default config through the link and prune the installed skills.
#   dotagents: `npx @sentry/dotagents --user install`, so the skills of ~/.agents/agents.toml are installed.
#   janus-schedule: `janus schedule install`, so the scan agent stays installed. janus comes from
#     `cargo install --path` into ~/.cargo/bin; a missing binary fails the switch with that command.
# All run after every other home-manager step. A failure there fails the switch after those steps have run,
# but nix-darwin keeps the old system current (/run/current-system) until a switch passes or the Mac restarts.
# dotagents runs after lefthook and the guard, so the local steps run even when the network step fails.
# A missing clone fails the switch too.
# A fresh Mac clones nixhosts and nixfiles before its first switch, and that switch needs the network.
#
# The activation PATH holds only home-manager's own tools, because home.emptyActivationPath
# is true from stateVersion 22.11 on. lefthook calls git, npx needs node, and janus-schedule
# calls the cargo-installed janus.
# Each step runs in a subshell, so its PATH (and lefthook's cd) does not leak into later steps.
# dotagents' PATH also holds /opt/homebrew/bin, because proto's shims run Homebrew's proto.
# janus-schedule's PATH also holds ~/.cargo/bin, where cargo install puts janus.
#
# Sources, all in nix-community/home-manager at release-26.11:
#   home.activation, home.emptyActivationPath: modules/home-environment.nix.
#   run: lib/bash/home-manager.sh.
{ lib, ... }:
let
  afterOtherSteps = [
    "linkGeneration"
    "installPackages"
    "onFilesChange"
    "setDarwinDefaults"
    "setupLaunchAgents"
  ];
in
{
  home.activation = {
    lefthook = lib.hm.dag.entryAfter afterOtherSteps ''
      (
        cd "$HOME/Developer/LRNZ09/nixfiles"
        export PATH="/opt/homebrew/bin:$PATH"
        run /opt/homebrew/bin/lefthook install
      )
    '';

    dotagents-guard = lib.hm.dag.entryAfter afterOtherSteps ''
      (
        if [ ! -f "$HOME/.agents/agents.toml" ]; then
          errorEcho "~/.agents/agents.toml has no target."
          errorEcho "Run git restore configs/agents/agents.toml in the nixfiles clone, then switch again."
          errorEcho "Do not run a dotagents command before you restore it. It writes a default config, and the next switch removes every skill."
          exit 1
        fi
      )
    '';

    dotagents = lib.hm.dag.entryAfter (afterOtherSteps ++ [ "lefthook" "dotagents-guard" ]) ''
      (
        export PATH="$HOME/.proto/shims:/opt/homebrew/bin:$PATH"
        run npx --yes @sentry/dotagents@3.5.0 --user install
      )
    '';

    janus-schedule = lib.hm.dag.entryAfter afterOtherSteps ''
      (
        export PATH="$HOME/.cargo/bin:$PATH"
        if command -v janus >/dev/null 2>&1; then
          janus schedule install
        else
          errorEcho "janus not on the PATH; run"
          errorEcho "  cargo install --path ~/Developer/beautifoo/janus --locked"
          exit 1
        fi
      )
    '';
  };
}
