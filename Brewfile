tap "oven-sh/bun"
tap "nikitabobko/tap"

brew "neovim"
brew "node"
brew "fzf"
brew "tmux"
brew "git"
brew "ripgrep"
brew "fd"
brew "gh"
brew "prettierd"
brew "oven-sh/bun/bun", trusted: true
brew "llvm"
brew "eza"
brew "zsh-syntax-highlighting"

cask "alfred"
cask "orbstack"
cask "bruno"
cask "ghostty"
cask "nikitabobko/tap/aerospace", trusted: true
cask "gimp"
cask "zen"
cask "1password"
cask "godot-mono"
cask "arduino-ide"
# Preserve manually installed fonts: Homebrew cannot adopt a different version
# of an existing font file and aborts the bundle rather than overwriting it.
font_directories = [File.expand_path("~/Library/Fonts"), "/Library/Fonts"]
existing_fonts = font_directories.any? do |directory|
  Dir.glob(File.join(directory, "0xProtoNerdFont*.{ttf,otf}")).any? { |font| File.file?(font) }
end
cask "font-0xproto-nerd-font" unless existing_fonts
