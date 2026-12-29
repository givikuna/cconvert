nix build

nix run . -- "#f0a"                      # -> rgb(255, 0, 170)
nix run . -- "f0a"                       # -> rgb(255, 0, 170)
nix run . -- "#ff00aa"                   # -> rgb(255, 0, 170)
nix run . -- "rgb(255, 0, 170)"          # -> #ff00aa
nix run . -- "255, 0, 170"               # -> #ff00aa
nix run . -- --from hex 09f              # -> rgb(0, 153, 255)
nix run . -- --from=rgb "0 153 255"      # -> #0099ff

echo "#f0a" | ./result/bin/colorconv
printf "#fff\n#09f\nrgb(255, 0, 170)\n" | ./result/bin/colorconv
