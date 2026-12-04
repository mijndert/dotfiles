# dotfiles

## Install command line tools

```shell
xcode-select --install
```

## Clone this repository

```shell
mkdir -p ~/dev/personal
cd ~/dev/personal
git clone git@github.com:mijndert/dotfiles.git
cd dotfiles
```

## Run script

```shell
./install.sh
```

This installs everything in the `Brewfile` and symlinks every file under
`home/` to the same path under `$HOME`. An existing real file is kept as
`<name>.bak`. The script is safe to re-run.

On a work machine, run `touch ~/.work` first. That adds the work apps from the
`Brewfile` and loads `~/.config/zsh/work.zsh`.

Machine-specific shell settings go in `~/.zshrc.local`, which is not tracked.

## macOS defaults

```shell
./macos.sh
```

Sets Finder, Dock, keyboard and trackpad defaults and enables Touch ID for
sudo. Asks for your password and restarts Finder and the Dock.

## Layout

```
home/          mirrors $HOME, linked by install.sh
Brewfile       packages and apps
install.sh     bootstrap
macos.sh       system defaults
```
