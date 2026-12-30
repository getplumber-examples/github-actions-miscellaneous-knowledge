# Test 2026-12-30: an organization refuses the token

## Question

The `aquasecurity` organization has an IP allow list. On a GitHub-hosted runner, which reads of its public action
`aquasecurity/trivy-action` does GitHub refuse with the job's token, and which ones work without a token?

Context: Plumber reads the actions a workflow uses. When GitHub refuses the token, it has to read the public files another
way.

## Setup

One workflow, triggered on push to this branch, with two jobs:

| Job | Permissions | Does |
| --- | --- | --- |
| `probe` | `contents: read` | Asks REST, GraphQL, `raw.githubusercontent.com` and git for the same repository, with the token and without it |
| `plumber-v1` | `contents: read` | Runs Plumber v1, before the fix, on this branch |

`uses-refused-action.yml` uses the action and never runs. It's the file that Plumber reads. The control is
`probe.sh` on a laptop, where the token isn't refused.

## How to run

Push to this branch, or re-run the workflow from the Actions tab.

## Expected

- With the token, REST and GraphQL refuse the repository, and the raw file is a 403 or a 404.
- Without it, REST, the raw file and git work. GraphQL doesn't: it has no anonymous access.
- `plumber-v1` fails with exit 3: it can't read the action.

## Result

Not run yet.

## Conclusion

Not run yet.
