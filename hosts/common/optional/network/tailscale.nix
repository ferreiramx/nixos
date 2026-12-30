{ ... }: {
  # Tailscale: WireGuard mesh between my own devices, used to reach services
  # on this machine (the story reader on :8000) from outside the home network.
  # The module opens its own UDP port and sets the loose reverse-path check.
  # Nothing is exposed over the tailnet by itself — each service opens its
  # port on `tailscale0` explicitly. Log in once after the first rebuild:
  #   sudo tailscale up
  services.tailscale.enable = true;
}
