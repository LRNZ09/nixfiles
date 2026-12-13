# nixfiles

The declarative setup of the owner's Macs: what to install, which settings to write, and the owner's own tool configuration.

## Language

### Repositories

**nixfiles**:
The public flake: the shared modules and the owner's own tool configuration, with nothing private in it.
_Avoid_: dotconfigs (its old name), public repo

**nixhosts**:
The private flake that takes **nixfiles** as an input and adds the **Hosts**, the owner's identity, the work Homebrew list and tap, and the full guide.
_Avoid_: companion, private repo, private nixfiles, overlay

**Host**:
One Mac, named by its host name, with its own files in **nixhosts**.
_Avoid_: machine, box

**Work Mac**:
A **Host** that carries the work identity. On it, the **Work-term guard** refuses everything when its work rules are missing.
_Avoid_: work machine, company laptop

### Guards

**Work-term guard**:
The commit and push checks that keep employer names and secrets out of the owner's personal repos.
_Avoid_: term guard, gitleaks hooks

### Configuration

**Trial switch**:
A switch that builds from the local **nixfiles** clone instead of the pushed one, to try a change before it goes public.
_Avoid_: test switch, local switch

**Live link**:
A link from the home folder straight into the **nixfiles** clone, kept only for a file that a tool writes back to, so the write lands in the repo.
_Avoid_: out-of-store link, writable link, symlink
