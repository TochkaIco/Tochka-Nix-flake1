# Tochka's Nix Flake
This is a repo with my nix configuration. I try to run as much as of my desktop declaritively as possible.

## Repo structure
```
nix
├── configuration.nix
├── flake.lock
├── flake.nix
├── home.nix
└── .env.example
```
- ``connfiguration.nix`` holds most of the system-wide configurations, including terminal aliases and most of the packages installed.
- ``flake.nix`` flake's config, currently runs on ``unstable`` branch
- ``home.nix`` holds config overwrites for various applications and installs some user-level packages

## Initial setup
```
# Prepare
git clone https://github.com/TochkaIco/Tochka-Nix-flake1
mv ./Tochka-Nis-flake1 ./nix
```
At this point you will need to create and configure .env
```
cp .env.example .env
vi .env
```
```
# First rebuild
cd /home/tochka/nix; git add .; git status; sudo nixos-rebuild switch --impure --flake /home/tochka/nix/.#nixos
```
If you want to use my config for your own system you will, at the very least, need to change your username from my ``tochka`` user*

## Aliases
Here is the list of aliases defined in ``configuration.nix``:
- ``ll`` = ls -l
- ``gs`` = git status
- ``gl`` = git log
- ``gds`` = git diff --staged
- ``ga`` = git add .; git status
- ``gc-m`` = git commit -m
- ``gp`` = git push
- ``sail`` = ./vendor/bin/sail
- ``sailupd`` = sail down; sail up -d; sail npm run dev
- ``laratest`` - runs composer format (custom script), pest, rector
- ``rebuild`` - rebuilds the system with nixflake ``#nixos``
- ``rebuild-intensive`` - rebuilds the system with more ``max-jobs`` and ``cores`` allocated for the rebuild
- ``updatere`` - updates ``flake.lock``
