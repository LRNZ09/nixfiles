# Native home-manager modules, with live links only where a tool writes

fish, git and Ghostty are set with home-manager's own modules, not with links into a clone of hand-written files. Nix builds every config file, so a switch gives a new Mac the same setup with no hand-made links. Typed options and build checks catch a broken config before it lands. No plugin manager writes into a tracked folder. The setup uses home-manager as it is meant to be used. The cost: a change to these files needs a switch. `AGENTS.md`, `agents.toml` and `.prototools` stay **Live links** into the nixfiles clone, because a tool writes each one (memory saves, `dotagents add`, `proto pin`). A read-only store file would make those writes fail.

## Considered Options

- Links into a clone for every file, as dotconfigs did. An edit worked at once, with no switch. But nothing checked the files, and fisher wrote its plugins into the linked folder, next to the owner's own files.
- Read-only store files for every file, the three tool-written ones too. Memory saves, `dotagents add` and `proto pin` would fail.

## Consequences

- fish comes from Nix, because home-manager's fish module always installs its own fish. nix-darwin does not manage the admin user's login shell, so `chsh` runs once by hand.
- fisher is gone. The only fish plugin, plugin-git, comes from nixpkgs.
- The **Work-term guard**'s hooks are Nix settings, so its tests build the git config with Nix first.
- nixhosts writes the owner's identity as two files, `~/.config/git/config-local` and `config-work`, not as `programs.git` settings. The **Work-term guard** treats an existing `config-work` as the sign of a **Work Mac**, and fails closed there when the work rules are missing.
- Those two identity files now live in the Nix store, which every local user can read. Before, they were `0600` files. This is by design.
