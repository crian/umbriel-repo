# umbriel-repo

Arch Linux repository for `umbriel-git` and `xdg-desktop-portal-umbriel-git`,
built automatically by GitHub Actions and served from GitHub Pages.

## Packages

| Package | Description |
| --- | --- |
| `xdg-desktop-portal-umbriel-git` | XDG desktop portal backend (built first) |
| `umbriel-git` | Umbriel, built against the portal above |

Both packages are tracked from the AUR and rebuilt from the latest `git`
sources. The repository database is `umbriel.db.tar.zst`.

## Install

Add the repository to `/etc/pacman.conf`:

```ini
[umbriel]
SigLevel = Optional TrustAll
Server = https://crian.github.io/umbriel-repo/$arch
```

Then install:

```bash
sudo pacman -Syu
sudo pacman -S umbriel-git
```

`xdg-desktop-portal-umbriel-git` is pulled in as a dependency.

## Notes

- Packages are unsigned; the repository is configured with
  `SigLevel = Optional TrustAll`.
- Only `x86_64` is built and published.
- Builds run daily, so a package may lag a few hours behind upstream `git`.
