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

Pending the run.

## Conclusion

Pending the run.
