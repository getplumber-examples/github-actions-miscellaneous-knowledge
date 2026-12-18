# Test 2026-12-18: lockfile partial onboarding

## Question

When `.github/workflows/actions.lock` lists some workflows under `workflows:` and not others, does a workflow it does not list still run, and at which commit do its actions run?

Asked by getplumber/plumber#658. It contradicts lab 04 of [Exypte/lock-file-consumer](https://github.com/Exypte/lock-file-consumer) (October 2026), where a workflow removed from `workflows:` stopped with `startup_failure` "missing a lockfile".

## Setup

Three workflows run on the same push to this branch:

| Workflow | In `workflows:` | Action | Entry under `dependencies:` |
|---|---|---|---|
| `listed.yml` | yes | `actions/checkout@v4` | yes |
| `unlisted-locked-dep.yml` | no | `actions/checkout@v4` | yes (the same entry) |
| `unlisted-other-dep.yml` | no | `actions/github-script@v7` | no |

The lockfile was made with `gh actions-lock --no-narrow .github/workflows/listed.yml` (v0.5.0, format `v0.0.3`). Its `actions/checkout@v4` entry was then edited to record the commit of `v4.1.0` (`8ade135a41bc03ea155e62e844d188df1ea18608`) instead of the current `v4` head (`11d5960a326750d5838078e36cf38b85af677262`). The "Set up job" log of each run says which of the two commits ran.

## How to run

Push to the branch, or re-run the three workflows from the Actions tab.

## Expected

If GitHub now applies the lockfile per workflow (#658): `listed.yml` runs `8ade135`, and both unlisted workflows run with their tags resolved live (`11d5960` for checkout), with no lockfile line in their logs.

If GitHub still enforces coverage once the file exists (lab 04): both unlisted workflows stop with `startup_failure` "missing a lockfile".

## Result

Pending the run.

## Conclusion

Pending the run.
