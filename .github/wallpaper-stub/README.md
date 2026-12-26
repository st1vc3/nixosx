# wallpaper stub

CI stand-in for the private `wallpaper` flake input, which is fetched over
SSH and unreachable from GitHub Actions. The workflow substitutes this
directory with `--override-input wallpaper path:./.github/wallpaper-stub`.

`abstract/red.jpg` is a solid-colour placeholder for the initial wallpaper
that the activation script in `configuration.nix` sets with `desktoppr`. The
stub has to carry every path the configuration resolves inside the input,
not just a store path to interpolate.
