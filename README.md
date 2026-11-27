# umbriel-repo

pacman repo for `umbriel-git` and `xdg-desktop-portal-umbriel-git`, built by
GitHub Actions and served from GitHub Pages.

## Install

```ini
[umbriel]
SigLevel = Optional TrustAll
Server = https://crian.github.io/umbriel-repo/$arch
```

```bash
sudo pacman -Syu
sudo pacman -S umbriel-git
```

## Build

- Pages source: GitHub Actions
- Workflow: Build package repository
- Schedule: 03:00 UTC and push to `main`
- Packages: unsigned, x86_64
