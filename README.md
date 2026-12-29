# cconvert

Color converting shell tool in OCaml

How to use:

```bash
cconvert -- "#f0a"                    # -> rgb(255, 0, 170)
cconvert -- "f0a"                       # -> rgb(255, 0, 170)
cconvert -- "#ff00aa"                 # -> rgb(255, 0, 170)
cconvert -- "rgb(255, 0, 170)"        # -> #ff00aa
cconvert -- "255, 0, 170"               # -> #ff00aa
cconvert -- --from hex 09f              # -> rgb(0, 153, 255)
cconvert -- --from=rgb "0 153 255"      # -> #0099ff
```

How to install:

Add as an input:

```nix
{
    inputs = {
        nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

        cconvert = {
            url = "github:givikuna/cconvert";
            inputs.nixpkgs.follows = "nixpkgs";
        };
    };
}
```

And use it as a package anywhere in `home-manager` or `configuration`:

- `inputs.cconvert.packages.${pkgs.stdenv.hostPlatform.system}.default`
