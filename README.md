# Test 2026-12-18: checkout v1 credentials

## Question

Does `actions/checkout@v1` leave the job's token in `.git/config`, where a later `git push` or an uploaded artifact of the workspace would pick it up?

Asked by getplumber/plumber#699. v1 has no `persist-credentials` input; its runner plugin (`actions/runner`, `src/Runner.Plugins/Repository/v1.0/GitSourceProvider.cs`) passes the token with `-c http.extraheader=…` on the fetch command line and removes any `extraheader` left in the config.

## Setup

One workflow, a matrix over `actions/checkout@v1` and `@v4` (the control: v4 persists credentials by default). The job has `contents: write`. After the checkout it:

1. lists the `extraheader` entries of `.git/config` and counts the lines naming `authorization`;
2. uploads the workspace, `.git` included, as an artifact;
3. runs `git push` to a scratch branch with no token of its own, which only works when the checkout left one behind. A failed push fails the job.

## How to run

Push to the branch, or re-run from the Actions tab.

## Expected

v1: no `extraheader`, 0 lines, the artifact's `.git/config` holds no token, the push fails. v4: one `extraheader`, 1 line, the artifact's `.git/config` holds the header, the push succeeds.

## Result

Run [50283183826](https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/actions/runs/50283183826) on 2026-12-18. `actions/checkout@v1` resolved to `50fbc622fc4ef5163becd7fab6573eac35f8462e`.

| | v1 (job 155094361393) | v4 (job 155094361740) |
|---|---|---|
| Checkout command | `git -c http.extraheader="AUTHORIZATION: basic ***" fetch ...` | writes the header into `.git/config` |
| `extraheader` lines in the uploaded workspace's `.git/config` | 0 | 1 (`extraheader = AUTHORIZATION: basic ...`) |
| `git push` with no token | failed, exit 128 (`##[error]git push failed (exit 128)`) | succeeded, created `scratch/checkout-v4-50283183826` (deleted after the run) |

## Conclusion

`actions/checkout@v1` leaves no credential behind: the token is only on the fetch's command line, the uploaded workspace holds none, and a later `git push` has nothing to use. v4 with its defaults leaves the header in `.git/config`, ships it in the artifact, and lets the push through.
