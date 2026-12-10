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

Not run yet.

## Conclusion

Not run yet.
