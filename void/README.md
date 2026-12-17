# Void Linux packaging

An `xbps-src` template for installing Utumno as a real system package on Void
Linux. Void has no AUR-style overlay, so using this means dropping the
template into a local checkout of `void-packages`.

## One-time setup

```
git clone --depth 1 https://github.com/void-linux/void-packages.git
cd void-packages
./xbps-src binary-bootstrap
```

## Add this template

From this repo:

```
cp -r void/srcpkgs/utumno /path/to/void-packages/srcpkgs/
```

(symlink instead of `cp` if you want `git pull` here to keep it in sync.)

## Build & install

```
cd /path/to/void-packages
./xbps-src pkg utumno
sudo xbps-install --repository=hostdir/binpkgs/d77 utumno
```

The template sets `repository=d77`, so the package lands in the `d77`
subfolder of `hostdir/binpkgs`.

This installs Utumno to `/usr/share/quickshell/utumno`, picked up by
`qs -c utumno` the same way as the manual `~/.config/quickshell/utumno`
install — see the [root README](../README.md) for how to start it from your
compositor.

## Notes

- The template fetches the tagged release tarball (`refs/tags/$version`).
  Bump `version` and recompute the checksum whenever you want to package a
  newer release, e.g.:
  `curl -sL https://github.com/dani-77/utumno/archive/refs/tags/<version>.tar.gz | sha256sum`.
- The template is a copy of the one in
  [`d77void/srcpkgs-d77`](https://github.com/d77void/srcpkgs-d77), which is
  the authoritative source.
- Everything in `depends` is already packaged in void-packages, so
  `xbps-src`/`xbps-install` pull it in automatically. `quickshell` itself is
  deliberately left out of `depends` (pinning it would hold back system
  upgrades) — install it yourself alongside this package. Optional pieces (a wallpaper daemon, PAM for the lock
  screen, `elogind` for the session menu, `cmus`/`ffmpeg`/`tmux` for the
  dashboard's music card and the music picker, `lm_sensors` for the
  dashboard's temperature card, `greetd`/`dwl` for the login greeter — see the
  [technical documentation](../doc/README.md#dependencies-void-linux)) are
  left out of `depends` since they're either already part of a typical
  desktop setup or a matter of choosing one of several alternatives.
- A ready-built binary is also kept in sync as part of the
  [`d77void/srcpkgs-d77`](https://github.com/d77void/srcpkgs-d77) collection,
  served from its SourceForge repo — no local build needed:

  ```sh
  sudo sh -c 'echo "repository=https://sourceforge.net/projects/d77void/files/d77void-repo" >> /etc/xbps.d/d77void.conf'
  sudo xbps-install -S
  sudo xbps-install utumno
  ```

  On musl, use `https://sourceforge.net/projects/d77void/files/d77void-musl`
  as the repository instead.
