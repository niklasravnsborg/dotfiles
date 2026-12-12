#!/bin/bash

# Homebrew
brew cleanup --prune=all

# Nix: user profiles (Home Manager, nix profile), then nix-darwin system generations
nix-collect-garbage --delete-older-than 30d
sudo nix-collect-garbage --delete-older-than 30d

# Docker
open -a Docker
docker system prune -a # Continue when Docker daemon is running
