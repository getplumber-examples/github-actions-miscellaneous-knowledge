# `pip` on the hosted runner images

Test from 2026-12-10, part of [github-actions-miscellaneous-knowledge](https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge).

## Question

Is `pip` on PATH on GitHub's hosted macOS runners, before any setup step? Does
`command -v pip || <download>` skip the download there?

## Setup

[`preinstalled-pip.yml`](.github/workflows/preinstalled-pip.yml) runs on every push to this branch (Markdown
changes are ignored) and on `workflow_dispatch`, with top-level `permissions: {}` and no action.

It has one job per image: `ubuntu-24.04`, `ubuntu-26.04`, `macos-15`, `macos-26` and `macos-latest`. Each job
runs `command -v` for `python3`, `pip3` and `pip`, once in the default shell and once with `shell: bash`. A
missing tool fails the step.

The Ubuntu jobs are the control, because the Ubuntu 24.04 image list names both Pip and Pip3. `python3` and
`pip3` show that the lookup works on macOS.

## How to run

Push a non-Markdown change to this branch, or re-run the workflow from the Actions tab.

## Expected

The macOS 15 and 26 image lists name Pip3 only, so `pip` is missing on the three macOS jobs and they fail.
Both Ubuntu jobs pass.

## Result

Run: [preinstalled pip](https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/actions/runs/48651989971).
Every job passed. The default shell and `shell: bash` gave the same paths.

| Job | Image | `python3` | `pip3` | `pip` |
| --- | ----- | --------- | ------ | ----- |
| `ubuntu-24.04` | `ubuntu24 20261129.29.1` | `/usr/bin/python3` | `/usr/bin/pip3` | `/usr/bin/pip` |
| `ubuntu-26.04` | `ubuntu26 20261129.15.1` | `/usr/bin/python3` | `/usr/bin/pip3` | `/usr/bin/pip` |
| `macos-15` | `macos15 20261207.0585.1` | `/opt/homebrew/bin/python3` | `/opt/homebrew/bin/pip3` | `/Library/Frameworks/Python.framework/Versions/Current/bin/pip` |
| `macos-26` | `macos26 20261207.0551.1` | `/opt/homebrew/bin/python3` | `/opt/homebrew/bin/pip3` | `/Library/Frameworks/Python.framework/Versions/Current/bin/pip` |
| `macos-latest` | `macos26 20261130.0538.1` | `/opt/homebrew/bin/python3` | `/opt/homebrew/bin/pip3` | `/Library/Frameworks/Python.framework/Versions/Current/bin/pip` |

The hypothesis was wrong for macOS.

## Conclusion

`pip` is on PATH on the hosted macOS 15 and 26 runners, so `command -v pip || <download>` skips the download
there. The image lists only name Pip3: `pip` comes from the Python.framework directory, while `python3` and
`pip3` come from Homebrew. A tool missing from an image list can still be on PATH.
