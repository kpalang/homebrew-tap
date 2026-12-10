# qdigidoc4-homebrew

Homebrew tap for [DigiDoc4 Client](https://github.com/open-eid/DigiDoc4-Client),
the Estonian digital signature application.

## Install

One-liner (Homebrew taps the repo automatically):

```sh
brew install --cask kpalang/tap/qdigidoc4
```

Or tap first, then install by its short name:

```sh
brew tap kpalang/tap
brew install --cask qdigidoc4
```

Note: `brew install --cask kpalang/tap` does not resolve — Homebrew's
two-component `user/name` shorthand only works for formulae, so the cask must
be spelled `kpalang/tap/qdigidoc4` in the one-liner.

Requires macOS 14 (Sonoma) or newer. If your Homebrew refuses to load the
cask from this (non-official) tap, trust it explicitly:

```sh
brew trust --cask kpalang/tap/qdigidoc4
```

## How updates happen

A [scheduled GitHub Actions workflow](.github/workflows/update-cask.yml) runs
daily. It fetches the latest stable release of `open-eid/DigiDoc4-Client`,
verifies the macOS artifact, computes its SHA-256, and updates
[`Casks/qdigidoc4.rb`](Casks/qdigidoc4.rb) in place. The updated cask is committed,
audited with `brew audit`, and pushed to `master` only if the audit passes.
Every push is also audited by [CI](.github/workflows/ci.yml).

The updater can also be run manually:
- from the repository: *Actions → Update cask → Run workflow*
- locally: `./scripts/update-cask.sh`
