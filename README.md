# Dotfiles

Portable, XDG-first configuration managed with GNU Stow.

## Bootstrap

Run from this checkout:

```sh
./bootstrap.sh
```

The script accepts no arguments and supports:

- apt-based x86_64 or aarch64 Linux;
- Intel or Apple Silicon macOS with working [Xcode Command Line Tools](https://developer.apple.com/xcode/resources/) and a preinstalled [Homebrew](https://brew.sh/).

Homebrew itself is deliberately not installed. On Linux, `sudo` prompts normally while `apt-get` installs build tools, CA certificates, curl, Git, jq, GNU Stow, unzip, and Zsh. On macOS, Homebrew installs Git, jq, and GNU Stow; macOS supplies curl, certificates, and Zsh. The bootstrap never creates a passwordless sudo rule.

The direct downloads are pinned and SHA-256 verified before use:

- Bun 1.4.2
- uv 0.12.13
- rustup 1.29.1 with the stable minimal Rust/Cargo toolchain
- Zim Framework 1.20.1

Reruns are idempotent: packages may report already installed, matching pinned executables are retained, Zim modules are reconciled, and Stow links are restowed. A failed download, checksum mismatch, unsupported host, conflicting Stow target, or conflicting OMP skill link stops without adopting, deleting, or overwriting user configuration.

## XDG layout

Existing absolute XDG values are respected. Defaults are:

| Purpose | Default |
| --- | --- |
| Configuration | `$HOME/.config` |
| Data | `$HOME/.local/share` |
| State | `$HOME/.local/state` |
| Cache | `$HOME/.cache` |
| Executables | `$HOME/.local/bin` |

Bun is installed under `$XDG_DATA_HOME/bun`, with cache under `$XDG_CACHE_HOME/bun` and global executables in `$XDG_BIN_HOME`. uv uses its native XDG config, cache, data, and executable locations. rustup and Cargo use `$XDG_DATA_HOME/rustup` and `$XDG_DATA_HOME/cargo`. Zim uses `$XDG_DATA_HOME/zim`. Homebrew keeps its supported platform prefix while using `$XDG_CACHE_HOME/homebrew` and `$XDG_STATE_HOME/homebrew/logs` for cache and logs.

## Stow packages

Bootstrap automatically simulates and then restows exactly:

```text
agents ghostty git nvim opencode shell starship zsh
```

`worktrunk` remains tracked but is intentionally opt-in because a machine may carry repository-specific hooks:

```sh
stow --target="$HOME" worktrunk
```

## Local environment

Put secrets and machine-specific variables in `shell/.config/shell/env.d/*.env`. Git ignores these files. They load last, in filename order. Start from an example:

```sh
cd shell/.config/shell/env.d
cp 10-secrets.env.example 10-secrets.env
```

## Commit signing

The Git config signs all commits and tags. On a new machine, import the GPG key named in `user.signingKey` first, or commits fail.

## References

- [XDG Base Directory Specification](https://specifications.freedesktop.org/basedir-spec/latest/)
- Bun: [installation](https://bun.com/docs/installation), [global cache](https://bun.com/docs/pm/global-cache), and [`bunfig.toml`](https://bun.com/docs/runtime/bunfig)
- uv: [installer](https://docs.astral.sh/uv/reference/installer/), [storage](https://docs.astral.sh/uv/reference/storage/), and [configuration files](https://docs.astral.sh/uv/concepts/configuration-files/)
- rustup: [installation](https://rust-lang.github.io/rustup/installation/index.html), [manual installation](https://rust-lang.github.io/rustup/installation/other.html), and [environment variables](https://rust-lang.github.io/rustup/environment-variables.html)
- [Cargo home](https://doc.rust-lang.org/cargo/guide/cargo-home.html)
- [GNU Stow manual](https://www.gnu.org/software/stow/manual/stow.html)
- Homebrew: [installation](https://docs.brew.sh/Installation) and [manpage](https://docs.brew.sh/Manpage)
