# nix

standalone setup commands:

```bash
# enable flakes and stuff
mkdir -p ~/.config/nix && { [ -f ~/.config/nix/nix.conf ] || echo "experimental-features = nix-command flakes" > ~/.config/nix/nix.conf; }
# run home-manager
nix run home-manager/release-VERSION -- --flake . switch
```
