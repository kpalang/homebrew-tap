# kpalang/tap

A Homebrew tap for macOS software I want available via `brew`.

## Casks

| Cask | Description |
| ---- | ----------- |
| [`qdigidoc4`](Casks/qdigidoc4.rb) | [DigiDoc4 Client](https://github.com/open-eid/DigiDoc4-Client) — Estonian digital signature application |

## Install

```sh
brew install --cask kpalang/tap/<cask>
```

Or tap first and install by short name:

```sh
brew tap kpalang/tap
brew install --cask qdigidoc4
```

If Homebrew refuses a cask from this (non-official) tap, trust it explicitly:

```sh
brew trust --cask kpalang/tap/<cask>
```

## Updates

Casks are updated automatically by a [daily workflow](.github/workflows/update-cask.yml)
that tracks upstream releases, verifies artifacts, and pushes only after
`brew audit` passes. CI audits all casks on every push. For details, see the
cask or workflow you're interested in.
