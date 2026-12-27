# nixfiles

Shared nix-darwin and home-manager modules for the owner's Macs, and the owner's own tool configuration. Nothing private is in this repo. [GLOSSARY.md](GLOSSARY.md) defines the terms, and [docs/adr/](docs/adr/) records the main decisions.

## What is here

- `modules/`: `darwinModules.default`, the macOS settings and the Homebrew list for every Mac.
- `home/`: `homeModules.default`, the home-manager settings for fish, git and the `-currentHost` macOS settings, the **Live links**, and the activation steps.
- `configs/`: the files that the Live links point to (`agents/`, `proto/`), and `macos/reset.fish`, an opt-in reset of the macOS settings that the record leaves out.
- `checks/guard.nix`: a flake check for the git hooks of the **Work-term guard**.
- `bin/settings-drift`: lists each macOS setting whose value on this Mac differs from the record.

## Use it from a private flake

This flake builds no system itself. A private flake takes it as an input, adds a **Host** file for each Mac, and uses the nixpkgs, nix-darwin and home-manager inputs of this flake:

```nix
{
  inputs.nixfiles.url = "github:LRNZ09/nixfiles";

  outputs = { nixfiles, ... }: {
    darwinConfigurations."<host>" = nixfiles.inputs.nix-darwin.lib.darwinSystem {
      modules = [
        nixfiles.darwinModules.default
        nixfiles.inputs.home-manager.darwinModules.home-manager
        ./hosts/<host>.nix
        { home-manager.users."<user>".imports = [ nixfiles.homeModules.default ./hosts/<host>-home.nix ]; }
      ];
    };
  };
}
```

The Host files set what this flake leaves open, such as `nixpkgs.hostPlatform`, `system.primaryUser`, `system.stateVersion`, `home.stateVersion`, `home-manager.useUserPackages = true` (without it, Nix's fish is not at the path that `modules/shells.nix` lists in `/etc/shells`), the git identity in `~/.config/git/config-local` (and `config-work` on a **Work Mac**), and the Homebrew entries of that Mac.

`nixfiles.gitleaks` is the gitleaks that the hooks of the guard run. The default is the Homebrew one, `/opt/homebrew/bin/gitleaks`.

The hooks read `~/.config/gitleaks/default.toml` (`[extend] useDefault = true`), or `work.toml` when `~/.config/git/config-work` exists. Until that file exists, git refuses every commit and push. When angerona is not on the PATH, its hook lets a push through unchecked, with a note.

A normal switch builds the pushed nixfiles. To try a change before you push it, a **Trial switch** adds `--override-input nixfiles` for the local clone.

## The clone

The Live links point into the clone, so the clone must be at `~/Developer/LRNZ09/nixfiles`:

- `~/.claude/AGENTS.md` and `~/.pi/agent/AGENTS.md`: `configs/agents/AGENTS.md`
- `~/.agents/agents.toml`: `configs/agents/agents.toml`
- `~/.proto/.prototools`: `configs/proto/.prototools`

An edit to these files takes effect at once, with no switch. Each switch also runs `lefthook install` in the clone, so clone this repo before the first switch of a new Mac.

## Checks

```sh
nix flake check
npx --yes markdownlint-cli2@0.23.3 "**/*.md"
```

`nix flake check` builds `checks.<system>.guard`. It renders `home/git.nix` and runs `bin/gitleaks-hooks.bats` on the result and on `.lefthook/pre-push/gitleaks.sh`. It also builds `checks.<system>.modules`, which loads every module into a placeholder Mac and evaluates it without building it. lefthook runs gitleaks and markdownlint before each commit, and gitleaks before each push.

CI runs gitleaks over the full history, markdownlint and `nix flake check` on each push and pull request. On the first day of each month, a workflow opens a pull request that updates `flake.lock`. That pull request starts no other workflow, so run flake-check on its branch by hand.

## License

MIT. See [LICENSE](LICENSE).
