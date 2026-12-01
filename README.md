# Neovim config

Config Neovim minimal berbasis `vim.pack` (package manager bawaan Neovim 0.12) — tanpa lazy.nvim / Mason.

| Plugin | Fungsi |
|---|---|
| [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter) (branch `main`) | Syntax highlight & indent |
| [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig) | Konfigurasi LSP |
| [blink.cmp](https://github.com/Saghen/blink.cmp) + blink.lib + friendly-snippets | Autocomplete & snippet |
| [conform.nvim](https://github.com/stevearc/conform.nvim) | Format on save |
| [fzf-lua](https://github.com/ibhagwan/fzf-lua) | Cari file / grep / buffer |
| [claudecode.nvim](https://github.com/coder/claudecode.nvim) | Integrasi Claude Code |

Plugin terpasang otomatis saat Neovim pertama kali dibuka (versinya dikunci di `nvim-pack-lock.json`). Yang perlu disiapkan manual adalah **tool eksternal** di bawah ini.

---

## Ringkasan dependensi

| Tool | Dipakai oleh |
|---|---|
| Neovim **≥ 0.12** | `vim.pack`, `vim.lsp.config` |
| git, curl, unzip | `vim.pack`, download tool |
| gcc / C compiler, make | Compile parser treesitter |
| **tree-sitter CLI ≥ 0.26.1** | nvim-treesitter branch `main` (wajib) |
| **Rust (cargo)** | blink.cmp build native library-nya dengan `cargo build` |
| fzf, ripgrep, fd, bat | fzf-lua (files, live grep, preview) |
| Node.js + npm | LSP JS/TS/Vue/Svelte/Tailwind/ESLint |
| Go | gopls, gofmt, goimports |
| lua-language-server | LSP Lua |
| stylua | Format Lua |
| viu | Preview gambar (png/jpg/webp) di buffer |
| Claude Code CLI | claudecode.nvim |
| Nerd Font | Ikon di completion menu (opsional, dipasang di terminal) |

---

## 1. Package sistem

### Ubuntu / WSL Ubuntu

```sh
sudo apt update
sudo apt install -y git curl unzip build-essential ripgrep fd-find bat fzf
```

Di Ubuntu, `fd` dan `bat` terpasang dengan nama `fdfind` dan `batcat`. Buat alias agar fzf-lua menemukannya:

```sh
mkdir -p ~/.local/bin
ln -sf "$(command -v fdfind)" ~/.local/bin/fd
ln -sf "$(command -v batcat)" ~/.local/bin/bat
```

> `fzf` dari apt Ubuntu kadang versinya lama. Kalau fzf-lua mengeluh soal versi, pasang dari
> GitHub: `git clone --depth 1 https://github.com/junegunn/fzf ~/.fzf && ~/.fzf/install`

### Fedora

```sh
sudo dnf install -y git curl unzip gcc gcc-c++ make ripgrep fd-find bat fzf
```

(Di Fedora nama binary-nya sudah `fd` dan `bat`, tidak perlu alias.)

---

## 2. Neovim ≥ 0.12

Cek versi repo distro dulu (`nvim --version`). Kalau di bawah 0.12, pakai salah satu cara ini:

**Tarball resmi (Ubuntu, WSL, Fedora — semua sama):**

```sh
curl -LO https://github.com/neovim/neovim/releases/latest/download/nvim-linux-x86_64.tar.gz
sudo rm -rf /opt/nvim-linux-x86_64
sudo tar -C /opt -xzf nvim-linux-x86_64.tar.gz
sudo ln -sf /opt/nvim-linux-x86_64/bin/nvim /usr/local/bin/nvim
nvim --version
```

> Kalau release `latest` masih di bawah 0.12, ganti `latest/download` dengan `download/nightly`.

**Alternatif Ubuntu (PPA, yang dipakai di mesin asal):**

```sh
sudo add-apt-repository ppa:neovim-ppa/unstable
sudo apt update && sudo apt install -y neovim
```

---

## 3. Rust (cargo) + tool berbasis Rust

blink.cmp meng-compile library fuzzy-nya dengan `cargo` saat pertama kali dibuka, jadi Rust **wajib**.

```sh
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
source "$HOME/.cargo/env"

# tree-sitter CLI — JANGAN lewat npm (README nvim-treesitter melarangnya)
cargo install --locked tree-sitter-cli

# Formatter Lua & image viewer
cargo install stylua viu
```

---

## 4. Node.js + language server JS/TS

Pakai [nvm](https://github.com/nvm-sh/nvm):

```sh
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/master/install.sh | bash
# buka terminal baru, lalu:
nvm install --lts
```

Language server (semua global):

```sh
npm install -g \
  typescript \
  typescript-language-server \
  @vue/language-server \
  svelte-language-server \
  @tailwindcss/language-server \
  vscode-langservers-extracted
```

| Package | LSP di config |
|---|---|
| `typescript-language-server` + `typescript` | `ts_ls` |
| `@vue/language-server` | `vue_ls` (+ `@vue/typescript-plugin` di dalamnya, otomatis dipakai `ts_ls`) |
| `svelte-language-server` | `svelte` |
| `@tailwindcss/language-server` | `tailwindcss` |
| `vscode-langservers-extracted` | `eslint` |

**Prettier tidak dipasang global** — conform.nvim memakai prettier dari `node_modules` tiap project.
Untuk project Svelte tambahkan juga plugin-nya:

```sh
npm i -D prettier prettier-plugin-svelte
echo '{ "plugins": ["prettier-plugin-svelte"] }' > .prettierrc
```

---

## 5. Go

Ubuntu/WSL (versi terbaru dari go.dev):

```sh
curl -LO https://go.dev/dl/$(curl -s 'https://go.dev/VERSION?m=text' | head -1).linux-amd64.tar.gz
sudo rm -rf /usr/local/go && sudo tar -C /usr/local -xzf go*.linux-amd64.tar.gz
```

Fedora: `sudo dnf install -y golang` (atau cara tarball di atas).

Lalu LSP & formatter:

```sh
go install golang.org/x/tools/gopls@latest
go install golang.org/x/tools/cmd/goimports@latest
```

---

## 6. lua-language-server

Tidak ada di npm; pakai binary release:

```sh
mkdir -p ~/.local/share/lua-language-server ~/.local/bin
cd ~/.local/share/lua-language-server
curl -L "$(curl -s https://api.github.com/repos/LuaLS/lua-language-server/releases/latest \
  | grep -o 'https://[^"]*linux-x64.tar.gz' | head -1)" | tar xz
ln -sf ~/.local/share/lua-language-server/bin/lua-language-server ~/.local/bin/lua-language-server
cd -
```

(Fedora juga bisa: `sudo dnf install -y lua-language-server`.)

---

## 7. PATH

Pastikan baris ini ada di `~/.zshrc` / `~/.bashrc`:

```sh
export PATH="/usr/local/go/bin:$HOME/go/bin:$HOME/.cargo/bin:$HOME/.local/bin:$PATH"
```

Buka terminal baru, lalu cek semuanya ada:

```sh
for b in nvim git gcc tree-sitter cargo fzf rg fd bat node npm go gopls goimports \
         lua-language-server stylua viu typescript-language-server vue-language-server \
         svelteserver tailwindcss-language-server vscode-eslint-language-server; do
  printf "%-32s %s\n" "$b" "$(command -v $b || echo 'TIDAK ADA')"
done
```

---

## 8. Claude Code (untuk claudecode.nvim)

```sh
curl -fsSL https://claude.ai/install.sh | bash
```

Lalu login dengan `claude`. Keymap: `<leader>ac` toggle, `<leader>as` (visual) kirim seleksi.

---

## 9. Pasang config

```sh
# backup config lama kalau ada
mv ~/.config/nvim ~/.config/nvim.bak 2>/dev/null
mv ~/.local/share/nvim ~/.local/share/nvim.bak 2>/dev/null

git clone https://github.com/irwNd2/nvim.git ~/.config/nvim
nvim
```

Saat pertama dibuka:

1. `vim.pack` menanyakan konfirmasi install plugin → jawab **y**.
2. blink.cmp meng-compile library-nya dengan cargo (±1 menit).
3. Parser treesitter terpasang di background (lihat progress di `:messages`).

Setelah selesai, restart Neovim lalu cek:

```vim
:checkhealth vim.pack
:checkhealth nvim-treesitter
:checkhealth vim.lsp
```

---

## Khusus WSL

- **Clipboard**: config memakai `clipboard=unnamedplus`. Neovim di WSL memakai `clip.exe` /
  PowerShell secara otomatis; kalau terasa lambat, pasang
  [win32yank](https://github.com/equalsraf/win32yank) dan taruh `win32yank.exe` di PATH.
- **Font**: pasang [Nerd Font](https://www.nerdfonts.com/) (mis. JetBrainsMono Nerd Font) di
  **Windows**, lalu pilih di Windows Terminal → Settings → Profile Ubuntu → Appearance.
- Simpan project di filesystem Linux (`~/...`), bukan `/mnt/c/...` — LSP & treesitter jauh lebih cepat.

## Update

```vim
:lua vim.pack.update()
```

Neovim membuka tab berisi daftar perubahan; ketik `:w` untuk menerapkan (atau `:q` untuk batal).
Lalu commit `nvim-pack-lock.json` supaya mesin lain memakai versi yang sama.
Untuk parser treesitter: `:TSUpdate`.
