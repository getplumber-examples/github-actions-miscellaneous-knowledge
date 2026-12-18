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

## Part 2: same-repo reusable workflows (added 2026-12-18, after the first result)

**Question.** A job of a reusable workflow of the same repository: does the lockfile listing of the caller count, or the one of the called workflow?

**Setup.** Two callers, each calling a reusable workflow of this repository that runs `actions/checkout@v4`:

| Caller (push) | Caller in `workflows:` | Called workflow | Called workflow in `workflows:` |
|---|---|---|---|
| `caller-listed.yml` | yes (`[]`, as `gh actions-lock` writes it) | `callee-unlisted.yml` | no |
| `caller-unlisted.yml` | no | `callee-listed.yml` | yes |

The lockfile was rewritten with `gh actions-lock --no-narrow` on `listed.yml`, `caller-listed.yml` and `callee-listed.yml`. It keeps the `v4.1.0` commit for `actions/checkout@v4`.

**Expected.** Unknown, no hypothesis: either the caller's listing decides (the `caller-listed` chain runs `8ade135`), or the called workflow's listing does (the `caller-unlisted` chain runs `8ade135`), or one of them stops with `startup_failure`.

**Result.** Both chains succeeded on the push of `04eba29`:

| Chain | Run | Lockfile line in the called job | Commit downloaded |
|---|---|---|---|
| `caller-listed` → `callee-unlisted` | [50274239504](https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/actions/runs/50274239504) | none | `actions/checkout@v4 (SHA:11d5960a326750d5838078e36cf38b85af677262)`, the live `v4` |
| `caller-unlisted` → `callee-listed` | [50274239537](https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/actions/runs/50274239537) | `Using locked action versions from the workflow's lockfile` | `actions/checkout@v4 (SHA:8ade135a41bc03ea155e62e844d188df1ea18608)`, the locked `v4.1.0` |

Part 1 gave the same result again on this push (runs [50274239491](https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/actions/runs/50274239491) and [50274239658](https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/actions/runs/50274239658)).

**Conclusion.** The listing of the workflow that holds the step decides. A job of a same-repo reusable workflow runs its actions at the locked commits when the called workflow is listed, whatever its caller, and at the live tag when it is not, even behind a listed caller.

## Result (part 1)

All three runs succeeded on 2026-12-18 (push of `838c11a`):

| Workflow | Run | Lockfile line in "Set up job" | Commit downloaded |
|---|---|---|---|
| `listed.yml` | [50273932703](https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/actions/runs/50273932703) | `Using locked action versions from the workflow's lockfile` | `actions/checkout@v4 (SHA:8ade135a41bc03ea155e62e844d188df1ea18608)`, the locked `v4.1.0` |
| `unlisted-locked-dep.yml` | [50273932774](https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/actions/runs/50273932774) | none | `actions/checkout@v4 (SHA:11d5960a326750d5838078e36cf38b85af677262)`, the live `v4` |
| `unlisted-other-dep.yml` | [50273932729](https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/actions/runs/50273932729) | none | `actions/github-script@v7 (SHA:f28e40c7f34bde8b3046d885e986cb6290c5673b)`, the live `v7` |

No run stopped with `startup_failure`.

## Conclusion (part 1)

GitHub applies the lockfile per workflow: only a workflow listed under `workflows:` runs its actions at the locked commits. A workflow the lockfile does not list runs as if there were no lockfile, even when the same action has an entry under `dependencies:`. Lab 04 of Exypte/lock-file-consumer (October 2026) no longer holds.
