# Test 2026-12-18: lockfile and same-repo actions

## Question

With `.github/workflows/actions.lock`, how does the runner treat actions of the same repository?

1. A `$/` composite action: do the remote actions it calls run at the commits the lockfile lists under the calling workflow?
2. A `./` composite action, which `gh actions-lock` cannot follow: does the job still start, and at which commit do the remote actions inside it run?
3. A listed workflow with a step that is neither listed nor in `dependencies:`: does the job start?
4. Does a `uses: $/.github/workflows/x.yml` job call run?

Asked by getplumber/plumber#707.

## Setup

`.github/actions/inner` is a composite action that runs `actions/github-script@v7`.

| Workflow | Steps | Lockfile listing |
|---|---|---|
| `self-composite.yml` | `uses: $/.github/actions/inner` | `actions/github-script@v7` |
| `local-composite.yml` | `actions/checkout@v4`, then `uses: ./.github/actions/inner` | `actions/checkout@v4` only |
| `out-of-sync.yml` | `actions/checkout@v4`, then `actions/setup-node@v4` | `actions/checkout@v4` only; `actions/setup-node` has no entry |
| `self-reusable-caller.yml` | job `uses: $/.github/workflows/self-reusable-callee.yml` | `[]` |
| `self-reusable-callee.yml` | `actions/checkout@v4` | `actions/checkout@v4` |

The lockfile was written with `gh actions-lock --no-narrow --ignore-local-actions` (v0.5.0, format `v0.0.3`) on these five workflows, before the `setup-node` step was added to `out-of-sync.yml`. Both entries were then edited to older commits, so the "Set up job" log tells a locked commit from a live one:

| Entry | Locked commit (edited) | Live commit of the tag |
|---|---|---|
| `actions/checkout@v4` | `8ade135` (`v4.1.0`) | `11d5960` |
| `actions/github-script@v7` | `e69ef54` (`v7.0.0`) | `f28e40c` |

## How to run

Push to the branch, or re-run the workflows from the Actions tab.

## Expected

1. `self-composite` runs `github-script` at `e69ef54`.
2. Unknown. Either the job stops at startup (what the `gh actions-lock` troubleshooting page says: "they'll fail when the lockfile is enforced"), or it runs `github-script` live at `f28e40c`.
3. Unknown. Either startup fails because the listed workflow misses a dependency, or `setup-node` runs live.
4. It runs, and the callee's `checkout` runs at `8ade135` (the called workflow's listing decides, test `2026-12-18-lockfile-partial-onboarding` part 2).

## Parts 2 to 4 (added 2026-12-18, after the first result)

Three more workflows, with their lines added to the lockfile by hand:

| Workflow | Steps | Lockfile listing |
|---|---|---|
| `out-of-sync-entry.yml` (part 2) | `actions/checkout@v4`, then `actions/github-script@v7` | `actions/checkout@v4` only; `actions/github-script@v7` has an entry |
| `self-composite-unlisted.yml` (part 2) | `uses: $/.github/actions/inner` | `[]` |
| `self-composite-partial.yml` (part 3) | `actions/checkout@v4`, then `uses: $/.github/actions/inner` | `actions/checkout@v4` only |
| `empty-listing-direct.yml` (part 4) | `actions/checkout@v4` | `[]` |

**Expected.** Unknown, no hypothesis: whether a step with an entry but missing from the workflow's listing is refused like one with no entry, and whether the steps inside a `$/` action are checked at startup or when they run.

## Part 5 (added 2026-12-18)

**Question.** A `./` composite whose remote action the workflow's entry lists anyway, because the workflow also uses it directly: does the step run, and at which commit?

**Setup.** `local-composite-listed.yml` runs `actions/checkout@v4`, then `./.github/actions/inner-checkout`, a composite that runs `actions/checkout@v4` too. Its entry lists `actions/checkout@v4` (added by hand).

**Expected.** Unknown, no hypothesis.

**Result.** Run [50321324049](https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/actions/runs/50321324049) succeeded. "Set up job" logs `Using locked action versions from the workflow's lockfile` and downloads `actions/checkout@v4 (SHA:8ade135…)`, the locked `v4.1.0`. The composite's step runs the same action with no other download and no error.

## Result

| Workflow | Run | Outcome | Log |
|---|---|---|---|
| `self-composite` | [https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/actions/runs/50313071332](https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/actions/runs/50313071332) | success | `Using locked action versions from the workflow's lockfile`; the `$/` action is downloaded at the commit of the run (`e302e6c`); `actions/github-script@v7 (SHA:e69ef54…)`, the locked `v7.0.0` |
| `local-composite` | [https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/actions/runs/50313071566](https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/actions/runs/50313071566) | failure | `actions/checkout@v4 (SHA:8ade135…)` runs locked, then the `./.github/actions/inner` step fails: `##[error]lockfile missing pin for actions/github-script@v7` |
| `out-of-sync` | [https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/actions/runs/50313074114](https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/actions/runs/50313074114) | startup_failure, no job | `Invalid lockfile: The lockfile is missing \`actions/setup-node@v4\`. Regenerate it by running \`gh actions-lock\`.` |
| `self-reusable-caller` | [https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/actions/runs/50313071418](https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/actions/runs/50313071418) | success | the call resolves to `self-reusable-callee.yml@refs/heads/<branch> (e302e6c…)`; the callee runs `actions/checkout@v4 (SHA:8ade135…)`, locked |
| `out-of-sync-entry` | [https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/actions/runs/50313302139](https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/actions/runs/50313302139) | startup_failure, no job | `The lockfile is missing \`actions/github-script@v7\`.` |
| `self-composite-unlisted` | [https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/actions/runs/50313296058](https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/actions/runs/50313296058) | success | no lockfile line; `actions/github-script@v7 (SHA:f28e40c…)`, the live `v7` |
| `self-composite-partial` | [https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/actions/runs/50313443673](https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/actions/runs/50313443673) | failure | `checkout` runs locked (`8ade135`), then the `$/.github/actions/inner` step fails: `##[error]lockfile missing pin for actions/github-script@v7` |
| `empty-listing-direct` | [https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/actions/runs/50313607864](https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/actions/runs/50313607864) | startup_failure, no job | `The lockfile is missing \`actions/checkout@v4\`.` |

## Conclusion

1. A `$/` action runs from the commit of the run, and the remote actions inside it run at the commits the lockfile lists under the calling workflow. A `uses: $/…` workflow call works, and the called workflow's own listing applies.
2. For a listed workflow, the runner checks the workflow's own `uses:` at startup: a reference missing from the workflow's listing stops the whole run with `startup_failure`, whether or not `dependencies:` has an entry for it. This holds for a `[]` listing too.
3. The actions inside a `./` or `$/` composite are checked when the step runs: one missing from the listing fails that step with `lockfile missing pin`, after the earlier steps ran. Since `gh actions-lock` cannot list what a `./` composite calls, such a step fails unless the workflow's listing names that reference for another reason.
4. The runtime check reads the workflow's listing, not where the reference comes from: a `./` composite's remote action that the listing names (because the workflow uses it too) runs at the locked commit (part 5).
5. Exception: under a `[]` listing the job gets no lockfile at runtime (no `Using locked action versions` line), so a `$/` composite runs its actions at their live refs.
