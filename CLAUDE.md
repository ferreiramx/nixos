# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository Overview

This is a personal NixOS configuration repository using flakes. It manages multiple machines with different hardware configurations and use cases through a modular, declarative approach.

## Key Commands

### Building and Switching
```bash
# Rebuild and switch to new configuration (current host)
sudo nixos-rebuild switch --flake .#

# Build specific host configuration
sudo nixos-rebuild build --flake .#mugendramon
sudo nixos-rebuild build --flake .#kiryu
sudo nixos-rebuild build --flake .#gigadramon

# Update flake inputs
nix flake update

# Home-manager operations
home-manager switch --flake .#aferreira@mugendramon
```

### Development
```bash
# Enter development shell with build tools
nix develop

# Format Nix files
nixfmt .

# Check flake
nix flake check

# Show flake info
nix flake show
```

## Architecture

### Directory Structure
- `hosts/` - Per-machine configurations
  - `mugendramon/` - Main desktop (AMD, ultrawide display, gaming)
  - `kiryu/` - Work laptop (ASUS Zephyrus, NVIDIA, HiDPI)
  - `gigadramon/` - Home server (headless, Home Assistant)
- `modules/` - Reusable NixOS modules
  - `global/` - Core system settings applied to all hosts
  - `optional/` - Feature modules enabled per-host basis
- `home/` - Home-manager user configurations
  - `aferreira/` - Main user configuration with desktop environments
  - `optional/` - Optional home-manager features
- `pkgs/` - Custom package definitions
- `overlays/` - Nixpkgs overlays for package modifications

### Module System
The configuration uses a layered approach:
1. **Global modules** (`modules/global/default.nix`) - Base system configuration
2. **Host-specific** (`hosts/<hostname>/default.nix`) - Hardware and host-specific settings
3. **Optional modules** - Feature modules imported as needed per host
4. **Home-manager** - User-space configuration, integrated per host

### Key Design Patterns

**Host Configuration Structure:**
Each host follows this pattern in `hosts/<hostname>/default.nix`:
- Import hardware configuration
- Set system hostname
- Enable/disable optional modules
- Configure host-specific services
- Define users and their home-manager configs

**Module Organization:**
Optional modules are feature-focused:
- Desktop environments (Hyprland, KDE)
- Graphics drivers (AMD, NVIDIA)
- Services (audio, virtualization, gaming)
- Hardware support (laptop, RGB, peripherals)

**Secrets Management:**
Uses SOPS with age encryption:
- Global secrets in `secrets/`
- Host-specific secrets in `hosts/<hostname>/secrets/`
- Keys stored in `.sops.yaml`
- Access through `config.sops.secrets.<name>`

## Important Configuration Details

### Graphics Configuration
- **AMD** (mugendramon): Open drivers with hardware acceleration
- **NVIDIA** (kiryu): Prime offload with integrated/dedicated GPU switching
- Monitor configurations in `modules/optional/desktop/<wm>/monitors.nix`

### Desktop Environments
Primary: Hyprland (Wayland compositor)
- Configuration split across multiple files in `home/aferreira/features/desktop/hyprland/`
- Waybar, rofi, dunst integrations
- Custom keybindings and workspace rules

Secondary: KDE Plasma
- Enabled via `modules/optional/desktop/kde.nix`

### Networking
- NetworkManager for general connectivity
- Tailscale for VPN mesh networking
- Host-specific firewall rules

### Development Tools
The configuration includes comprehensive development environments:
- Multiple programming languages (Rust, Go, Python, Node.js)
- Container tools (Docker, Podman)
- Version control (Git with delta diff viewer)
- Shell enhancements (Fish with custom aliases)

## Working with This Repository

### Adding New Packages
1. System packages: Add to host's `default.nix` or create new optional module
2. User packages: Add to `home/aferreira/default.nix` or feature modules
3. Custom packages: Create derivation in `pkgs/` and add to overlay

### Modifying Desktop Configuration
- Hyprland config: Edit files in `home/aferreira/features/desktop/hyprland/`
- Theme changes: Modify `home/aferreira/features/theming/` 
- Application configs: Update respective files in `home/aferreira/features/`

### Managing Secrets
```bash
# Edit secrets file
sops hosts/<hostname>/secrets/secrets.yaml

# Add new secret key
age-keygen

# Update .sops.yaml with new keys
```

### Testing Changes
Always test configuration changes before applying:
```bash
# Build without switching
sudo nixos-rebuild build --flake .#

# Test in VM (if applicable)
nixos-rebuild build-vm --flake .#

# Dry-run home-manager changes
home-manager build --flake .#
```

## Host-Specific Notes

### mugendramon (Desktop)
- Primary development machine
- Dual monitor setup with ultrawide
- Gaming capabilities with Steam and Heroic
- Full RGB control via OpenRGB

### kiryu (Laptop)
- NVIDIA Optimus support for power efficiency
- HiDPI scaling configurations
- Battery optimization via TLP
- Touchpad gestures enabled

### gigadramon (Server)
- Headless operation
- Home Assistant in Docker
- Minecraft server capability
- Remote access via SSH only