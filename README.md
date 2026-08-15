# git-alias-pack

A small collection of git aliases plus one push helper. The aliases live in a
separate file that your `~/.gitconfig` includes, so nothing here overwrites
settings you already have.

## Why this exists

I kept typing the same long git commands, and I kept force pushing to `main` by
accident. This pack fixes both without a plugin manager.

## What you get

- `git st` for a short status with the branch name
- `git lg` for a one-line graph with relative dates
- `git undo` to drop the last commit but keep the changes
- `git wip` to stash everything, including untracked files
- `git safe-push`, which refuses `--force` on protected branches
- plain config tweaks: fetch pruning, rebase autosquash, `main` as default branch

## Install

```
git clone https://github.com/e1xzq/git-alias-pack
cd git-alias-pack
./install.sh
```

`install.sh` copies `gitconfig.aliases` to `~/.gitconfig.aliases`, backs up an
existing copy, and appends the include line to `~/.gitconfig` once. Running it
twice is safe.

## Edge cases worth knowing

- `git safe-push` reads `GIT_SAFE_PUSH_PROTECTED` for a different branch list;
  the default is `main master`.
- `--force` is only allowed outside that list and always uses
  `--force-with-lease`.
- `git undo` runs `reset --soft HEAD~1`, so staged work stays staged.
- The aliases are plain git config, so any tool that shells out to git sees them.

## Caveats

- Written for bash. Without bash, use the alias file alone and skip the scripts.
- The installer writes to your home directory. It is short; read it first.

## Tests

```
bash tests/run_tests.sh
```

The suite checks script syntax, verifies the aliases exist, and confirms the
guard blocks a force push to `main`.
