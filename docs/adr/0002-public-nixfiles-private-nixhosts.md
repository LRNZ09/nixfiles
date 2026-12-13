# Public nixfiles and private nixhosts, joined by the pushed nixfiles

The setup is two flakes. **nixfiles** is public. It holds the shared modules and the owner's tool configuration. It is the old dotconfigs repo, renamed, so it keeps that repo's history, and the old URL redirects. **nixhosts** is private. It holds the **Hosts**, the owner's identity, the work Homebrew list and tap, and the full guide, and it takes nixfiles as a `github:` input. A normal switch builds the pushed nixfiles, so what runs is what is pushed, and nixhosts' lock records it. To try a change before it goes public, a **Trial switch** adds `--override-input` for the local clone. That flag never writes the lock.

## Considered Options

- One private repo. No input to update, but the public configuration and its history stop being public.
- A new public repo, with dotconfigs archived. A clean history, but the history of the same files stays in a second repo.
- A relative path input (`path:../nixfiles`). Lix refuses it: the path points outside the flake's copy in the store.
- An absolute `git+file:` input. It names the home path, and the push guard refuses any push that does.
- The local clone on every switch. Edits apply sooner, but nixhosts' lock no longer records what runs.
