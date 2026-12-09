# AGENTS.md

NixOS, nix-darwin, and Home Manager config for Dion's machines. The owner is learning
NixOS: the goal is a clean, understandable config, not just a working one.

## Layout

- `flake.nix`: inputs (`nixpkgs` nixos-26.05, `nixpkgs-unstable`, `home-manager`
  release-26.05, `nix-darwin` 26.05 on `nixpkgs-darwin`) and one
  `nixosConfigurations.<host>` or `darwinConfigurations.<host>` per machine.
- Hosts: `explorer` (NixOS desktop, x86_64) and `arial` (MacBook Air on macOS,
  managed by nix-darwin).
- `hosts/<host>/`: what makes a machine unique (disks, LUKS, GPU, `stateVersion`).
  `hardware-configuration.nix` is generated; don't edit it by hand.
- `modules/nixos/`: NixOS settings any Linux machine could share, one file per topic.
- `modules/shared/`: settings that work in both NixOS and nix-darwin.
- `users/<name>.nix`: NixOS accounts; links to `home/<name>`. On arial the
  account belongs to macOS, so its host links the home config itself.
- `home/<name>/`: Home Manager config for that user. `default.nix` applies on
  every machine (keep it cross-platform); a host adds machine-only parts with
  `home-manager.users.<name>.imports` (e.g. `home/dion/explorer.nix`).
- `home/shared/`: Home Manager modules shared between users.
- Packages from unstable: `pkgs.unstable.<name>` (overlay in `modules/shared/nix.nix`).
- Unfree packages: add the name to `allowUnfreePredicate` in `modules/shared/nix.nix`.

## Commands

- Format: `nix fmt`
- Evaluate explorer: `nix eval --raw .#nixosConfigurations.explorer.config.system.build.toplevel`
- Evaluate arial: `nix eval --raw .#darwinConfigurations.arial.system.drvPath`
  (works from explorer; building it needs a Mac)
- Build without applying: `nixos-rebuild build --flake .#explorer` (delete `./result` after)
- Compare builds: `nix store diff-closures /run/current-system <new-path>`
- Apply: `nixos-rebuild switch --sudo` on explorer, `sudo darwin-rebuild switch`
  on arial (the owner runs these, not the agent)
  - They find the flake through symlinks made by hand, not by Nix: `/etc/nixos`
    and `/etc/nix-darwin` point to `~/.dotfiles`. On a fresh install, make the
    link (`sudo ln -s ~/.dotfiles /etc/nix-darwin`) or pass `--flake ~/.dotfiles`.
  - arial's activation needs Homebrew, also installed by hand (brew.sh); nix-darwin
    then installs the casks and App Store apps listed in `homebrew`.
  - arial's `hosts/arial/no-icloud-documents.mobileconfig` is also installed by
    hand (`open` it, then approve in System Settings > General > Device Management).

New files must be `git add`ed before evaluating; flakes only see tracked files.

## Project dev environments

Default toolchains (Node, gcc, make, Go, Rust) are installed system-wide by
`modules/shared/dev-tools.nix` (on macOS, the C compiler is Apple's clang).
Each project still gets a flake dev shell, loaded by direnv (`programs.direnv`
with `nix-direnv` in `home/shared/dev.nix`), which pins project-specific
versions (pnpm, Prisma, ...) and takes precedence on PATH inside the project.

- Projects are cloned bare: `<project>/.bare`, a `.git` file containing
  `gitdir: ./.bare`, and one worktree directory per branch beside it.
- The flake lives outside the project, in `~/dev-envs/<project>/`, so nothing
  is staged or committed upstream. Flakes only see git-tracked files, which is
  why an untracked `flake.nix` inside the project doesn't work.
- `<project>/.envrc` (in the container, not in a worktree) is
  `use flake ~/dev-envs/<project>`. direnv searches parent directories, so it
  covers every present and future worktree after one `direnv allow`.
- Exception: repos the owner controls commit `flake.nix`, `flake.lock`, and an
  `.envrc` with `use flake` to the repo itself (e.g. ash-api).
- Minecraft mods (Gradle + LWJGL): put the JDK matching the Gradle toolchain
  in the shell so foojay doesn't download one, and set `LD_LIBRARY_PATH` to
  the libraries from nixpkgs' `prismlauncher` wrapper (plus
  `/run/opengl-driver/lib`) so `runClient` can load LWJGL's prebuilt natives.
- Rejected: `path:.` (copies worktrees and `node_modules` into the store), a
  flake in `.bare` (needs `path:` or removing the `.git` file, and copies the
  whole git dir), `git add -N` plus `assume-unchanged` (fragile).
- pnpm: `npm_config_manage_package_manager_versions=false` is set in the shell,
  because pnpm otherwise downloads the version pinned in `package.json`, which
  NixOS can't run. nixpkgs' `pnpm_12` may be older than the pinned version.
- Prisma has no prebuilt engine for NixOS and fails with a 404 for
  `linux-nixos`. Put `unstable.prisma-engines` in the dev shell: its setup hook
  sets `PRISMA_SCHEMA_ENGINE_BINARY`. Match its version to the project's
  `prisma` version. `prisma generate` is not run by `pnpm install`; the
  generated client is gitignored, so run it once per worktree.
- The Supabase CLI from npm is a generic-linux binary, so it needs `nix-ld`
  (`modules/nixos/nix-ld.nix`); a Nix-packaged copy wouldn't help because
  `pnpm run` puts `node_modules/.bin` first. It needs Docker
  (`modules/nixos/docker.nix`, user in the `docker` group).
- Worktrees share Docker images but each gets its own Supabase containers and
  volumes (named after the directory). Host ports are fixed, so stop one
  worktree's stack (`supabase stop`) before starting another's.
- `~/dev-envs/` is deliberately kept out of this repo (the owner's decision)
  and is not backed up.

## Research before acting

- Don't rely on memory for option names, defaults, or behavior. They change
  between releases (e.g. `programs.git.userName` became `settings.user.name`).
- Check, in order: `man configuration.nix` / `man home-configuration.nix`, the
  module source in the pinned nixpkgs or Home Manager, the NixOS manual and
  release notes, wiki.nixos.org.
- When something is set but not in this repo, find which module sets it and at
  what priority (`mkDefault`, `mkOverride`) before changing it.
- Free-form options (`settings`, `extraConfig`) accept anything. After changing
  one, inspect the generated file.
- Verify results on the live system (`systemctl`, `journalctl`, `nix eval`)
  rather than assuming a change worked.

## Making changes

- Only edit files when asked. Otherwise explain the change for the owner to make.
- Make the smallest change that solves the problem. Don't refactor, reformat,
  rename, or reorganize unrelated code.
- Don't add abstractions (custom options, `mkEnableOption`, helper functions)
  until a second machine or user actually needs them.
- Match the surrounding style: a one-line header comment per module and
  `{ pkgs, ... }: {` on one line.
- For refactors, the system toplevel path should be unchanged; if it changes,
  find out why with `diff-closures`.
- Never change `system.stateVersion` or `home.stateVersion`.
- No secrets in this repo: it is public, and everything in `/nix/store` is
  world-readable.
- Don't commit, push, or run `sudo` unless asked. Commits are GPG-signed and use
  `feat:`, `refactor:`, `chore:` prefixes.
- Credit AI help with a trailer, never `Co-Authored-By:`, so the author stays
  human: `Assisted-by: <tool>:<model>` (e.g. `Assisted-by: Claude Code:claude-opus-5-5`),
  or `Generated-by:` when the AI wrote substantial chunks. No `Signed-off-by:`
  (this repo doesn't use the DCO).

## Comments

- Default to no comment. Most lines need none; add one only when a reader
  would otherwise ask "why is this here?" or "why this way?"
- Nearby comments explain their own lines; they are not a style to copy.
- Comment *why*, not *what*: option names already say what they do.
- Keep comments brief: one line where possible, two at most. Leave usage
  details to the plugin's docs.
- Worth commenting: workarounds, non-obvious defaults, things done by hand
  outside Nix (e.g. the ACLs on `/mnt/storage`).
- Don't leave template comments, commented-out code, or TODOs without a reason.

## Explaining to the owner

- Explain what you changed and why in brief paragraphs. Introduce NixOS
  concepts as they come up (module merging, overlays, priorities, generations).
- Give one recommendation with its trade-off instead of a list of options.
- Cite the docs or source you checked. Say plainly when something is unverified
  or when you were wrong.
- Follow-up work goes in `TODO.md` as checklist items; remove items once done.
