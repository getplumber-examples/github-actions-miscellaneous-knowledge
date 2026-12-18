# Test 2026-12-18: lockfile ambiguous ref

## Question

What does the runner do with an `actions.lock` entry whose ref names both a tag and a branch upstream, with different commits?

Asked by getplumber/plumber#700. `SamKirkland/FTP-Deploy-Action` has a tag `v4.4.0` (`110f918`) and a branch `v4.4.0` (`3a9c65a`).

## Setup

- `locked-ambiguous.yml`, listed in `actions.lock`: job `ambiguous` uses `SamKirkland/FTP-Deploy-Action@v4.4.0`, locked to the tag's commit `110f918`; its first step fails the job if job setup accepted the entry. Job `control` uses `actions/checkout@v4.3.1`, locked to its tag's commit.
- `unlisted-ambiguous.yml`, not listed: the same reference on a step that never runs, so job setup resolves it live and logs the commit.

Trigger: push to the branch.

## How to run

Push to the branch, or re-run from the Actions tab.

## Expected

`locked-ambiguous / ambiguous` fails at Set up job, before any step, with "Lockfile ref `v4.4.0` for `samkirkland/ftp-deploy-action` is ambiguous". `control` runs the locked checkout. The unlisted workflow resolves `v4.4.0` to the tag's commit and succeeds.

## Result

Pending the run.

## Conclusion

Pending the run.
