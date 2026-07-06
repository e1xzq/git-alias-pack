# git-alias-pack

A small set of git aliases that lives in its own file and gets included from
`~/.gitconfig`.

## Install

```
git clone https://github.com/e1xzq/git-alias-pack
cd git-alias-pack
./install.sh
```

The installer copies the alias file into your home directory and appends the
include line once, so running it again is safe.

## Tests

```
bash tests/run_tests.sh
```
