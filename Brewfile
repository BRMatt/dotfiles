# Packages for every machine. Machine-specific packages live in
# Brewfile.<profile>, loaded below. The profile comes from
# $HOMEBREW_DOTFILES_PROFILE (brew drops other env vars),
# else ~/.config/dotfiles/profile (one word: personal or work).
#
#   echo personal > ~/.config/dotfiles/profile
#   brew bundle --file ~/dotfiles/Brewfile

# Shells and prompt
brew "fish"
brew "nushell"
brew "starship"
brew "zoxide"
brew "zsh"

# Editor
brew "neovim"
brew "lua-language-server"
brew "rust-analyzer"
brew "typescript-language-server"

# CLI tools
brew "asdf"
brew "aspell"
brew "awscli"
brew "bat"
brew "buf"
brew "coreutils"
brew "fzf"
brew "gh"
brew "git"
brew "gnuplot"
brew "graphviz"
brew "grpcurl"
brew "htop"
brew "hugo"
brew "jq"
brew "mkcert"
brew "nmap"
brew "node"
brew "ripgrep"
brew "stow"
brew "watch"
brew "wget"

# Apps
cask "1password"
cask "docker-desktop"
cask "ghostty"
cask "obsidian"
cask "raycast"
cask "rex-app"

# Fonts
cask "font-hack-nerd-font"
cask "font-meslo-lg"
cask "font-meslo-lg-nerd-font"

profile_file = File.expand_path("~/.config/dotfiles/profile")
profile = ENV["HOMEBREW_DOTFILES_PROFILE"].to_s.strip
profile = File.read(profile_file).strip if profile.empty? && File.exist?(profile_file)

if profile.nil? || profile.empty?
  warn "Brewfile: no profile set, installing core packages only (see top of #{__FILE__})"
else
  path = File.join(File.dirname(__FILE__), "Brewfile.#{profile}")
  abort "Brewfile: unknown profile #{profile.inspect}: #{path} does not exist" unless File.exist?(path)
  instance_eval(File.read(path), path)
end
