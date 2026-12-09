# meow meow it's my arch dotfiles

Everything is in **[Oxocarbon](https://github.com/nyoom-engineering/oxocarbon.nvim)** now: graphite greys with blue, purple, pink and cyan inks, the same hex values in every app.

## 📷 Screenshots

<a href="https://ibb.co/nD7cFm3"><img src="https://i.ibb.co/p3fzSwW/241215-16h09m42s-screenshot.png" alt="241215-16h09m42s-screenshot" border="0"></a>
<a href="https://ibb.co/YXnBMkX"><img src="https://i.ibb.co/1MyG5qM/241215-14h49m50s-screenshot.png" alt="241215-14h49m50s-screenshot" border="0"></a>
<a href="https://ibb.co/6B9k6t1"><img src="https://i.ibb.co/16ykHXd/241215-16h53m56s-screenshot.png" alt="241215-16h53m56s-screenshot" border="0"></a>

<sub>Screenshots are from the Dec 2024 rice; new Oxocarbon ones coming.</sub>

## ⚙️ System Details

> The rice started from [hyprdots](https://github.com/prasanthrangan/hyprdots) and is managed with [HyDE](https://github.com/HyDE-Project/HyDE).

- **OS**: Arch Linux
- **WM**: Hyprland (Lua config)
- **Theme**: Oxocarbon everywhere (Hyprland, Waybar, Kitty, Ghostty, btop, Neovim, Zed, atuin, LearnHarness, Lattice)
- **Bar**: Waybar
- **Terminals**: Ghostty, Kitty
- **Shell**: zsh + atuin history
- **Editors**: Zed, Neovim
- **Notification**: Dunst
- **Launchers**: Rofi, Albert
- **Lock / logout**: Swaylock, Wlogout
- **Theme manager**: HyDE
- **Agents**: Claude Code (settings + my own skills)

### Applications

```bash
neovim zed ghostty kitty btop lazygit atuin fastfetch albert
spicetify-cli vencord zen-browser obsidian
learnharness lattice   # study + research-writing apps, themes below
```

## 📁 Configuration Structure

```
dotfiles/
├── hypr/                  # Hyprland (hyprland.lua)
├── hyde/                  # HyDE settings (hyde.conf only)
├── waybar/                # Waybar
├── dunst/                 # Dunst
├── kitty/  ghostty/       # Terminals
├── zsh/  atuin/           # Shell + history
├── zed/  nvim/            # Editors
├── btop/  lazygit/  fastfetch/  albert/
├── rofi/  swaylock/  wlogout/
├── gtk-3.0/  qt5ct/  qt6ct/  kvantum/
├── themes/                # HyDE theme packs + wallpapers
├── spicetify/             # Spicetify config, themes, extensions (no Spotify app files)
├── chrome (zen-browser)/  # Zen userChrome
├── claude/                # Claude Code settings.json + skills (academic-pptx, humanize-writing, validate-idea)
├── learnharness/themes/   # Oxocarbon theme for LearnHarness
└── lattice/               # Oxocarbon theme for Lattice
```

## 🎨 Installing the app themes

- **LearnHarness:** copy `learnharness/themes/oxocarbon.json` to `~/.config/LearnHarness/data/themes/`, then pick **Oxocarbon** in Settings → Appearance.
- **Lattice:** in Lattice's theme settings, install a theme from file and choose `lattice/oxocarbon.lattice-theme.json` (dark and light variants).
- **Claude Code:** copy `claude/settings.json` to `~/.claude/` and the folders in `claude/skills/` to `~/.claude/skills/`.

No secrets live here: tokens, API keys, credentials and history files are never committed.
