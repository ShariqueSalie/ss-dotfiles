# S@LI3 OS - Dotfiles for Hyprland

An advanced configuration of Hyprland for Fedora. This repository is
Fedora-only.
Full featured desktop environment based on the dynamic tiling window manager Hyprland with adaptive material color themes based on the selected wallpaper for all components. Including a comprehensive selection of apps with the ability to customize the configuration to your personal needs.

Firefox is the default browser. Fedora uses firewalld and SELinux.

All profile paths, commands and helper apps use SAL1E names. The installer,
dock, power menu, settings app, launcher wrapper, Neovim config and SDDM theme
are vendored under `vendor/`, so the desktop install does not download any
upstream-branded installers.

### Desktop install

Graphical desktop (Fedora):

On Fedora x86_64 the desktop install also installs the gaming stack: Steam
with built-in Proton, Gamescope, GameMode and MangoHud (64- and 32-bit),
Lutris, Wine/Winetricks, Heroic (Flatpak), Vulkan/Mesa and extra codecs.
It enables RPM Fusion nonfree and, before Fedora 45, the
`christitustech/copr-fedora` Gamescope COPR.

Third-party repositories are only enabled after you approve them. When
the installer runs non-interactively, pass the flag:

```sh
curl -fsSL https://raw.githubusercontent.com/ShariqueSalie/ss-dotfiles/main/setup/install-desktop.sh | bash -s -- --enable-fedora-gaming-repos
```

### Gaming, programming and power on Fedora

Standalone Fedora installers:

```sh
bash setup/install-gaming.sh --enable-repos
bash setup/install-programming.sh
bash setup/install-power.sh
bash setup/install-nvidia.sh --enable-repos
```

- Gaming uses Fedora package IDs shared with ss-arch: `steam`, `akmod-nvidia`
  and `gstreamer1-plugins-ugly`; Heroic is a Flatpak.
- Programming installs the dnf toolchain plus the SAL1E Neovim config and
  Oh My Posh.
- Power installs `power-profiles-daemon`, `upower`, `brightnessctl`, the SAL1E
  power scripts and the logind power-key override. SELinux stays enabled.

Salie Utils catalog entries for Gaming and Programming are in
`salieos-utils/data/catalog/`. Fedora kernel choices match ss-arch in
`salieos-utils/data/kernels/fedora.toml`.



## Special Thanks

I want to thank the upstream Hyprland dotfiles community and all developers who create awesome configurations for our favorite tiling window manager, Hyprland.

