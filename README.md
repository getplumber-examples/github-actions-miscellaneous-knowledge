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

Run [50287709991](https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/actions/runs/50287709991) (locked) and [50287709640](https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/actions/runs/50287709640) (unlisted) on 2026-12-18, runner 2.338.2.

| Job | Outcome |
|---|---|
| `locked-ambiguous / ambiguous` (job 155109748999) | failed at Set up job, no step ran. Annotation: ``Lockfile ref `v4.4.0` for `samkirkland/ftp-deploy-action` is ambiguous: a branch and a tag with that name point to different commits`` |
| `locked-ambiguous / control` (job 155109749223) | ran the locked `actions/checkout@v4.3.1` |
| `unlisted-ambiguous / ambiguous` | succeeded; setup logged `Download action repository 'SamKirkland/FTP-Deploy-Action@v4.4.0' (SHA:110f9186c050f71550953127052e77650219c287)`, the tag's commit |

## Conclusion

A lockfile entry whose ref names both a tag and a branch upstream stops the job at setup: no version of the action runs, and no step of the job runs. Outside the lockfile the same reference resolves to the tag.
