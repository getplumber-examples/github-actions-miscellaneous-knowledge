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

## Result

Not run yet.
