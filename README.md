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
| `plumber-v1` | `contents: read` | Runs Plumber v1 on this branch, before and after the fix |

`uses-refused-action.yml` uses the action and never runs. It's the file that Plumber reads. The control is
`probe.sh` on a laptop, where the token isn't refused.

## How to run

Push to this branch, or re-run the workflow from the Actions tab.

## Expected

- With the token, REST and GraphQL refuse the repository, and the raw file is a 403 or a 404.
- Without it, REST, the raw file and git work. GraphQL doesn't: it has no anonymous access.
- `plumber-v1` fails with exit 3 before the fix, because it can't read the action, and succeeds after it.

## Result

Run [52806688225](https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/actions/runs/52806688225).
`probe` succeeds, and prints this on the runner:

| Read of `aquasecurity/trivy-action` | With the token | Without it |
| --- | --- | --- |
| REST: repository (stars, archived) | 200 | 200 |
| REST: commit, contents, tags, release | 403 | 200, from the 60 requests an hour of the address |
| GraphQL: repository | `FORBIDDEN` | 403, no anonymous access |
| GraphQL: advisories of the action | read | 403, no anonymous access |
| `raw.githubusercontent.com`: a file at a commit or a tag | 200 | 200 |
| git: list of the branches and tags | 409 refs | 409 refs |

The REST message:

```
Although you appear to have the correct authorization credentials, the `aquasecurity` organization has an IP allow list enabled, and your IP address is not permitted to access this resource.
```

The GraphQL error is on the field of that repository only, and the other fields of the query are answered:

```
{"type":"FORBIDDEN","path":["r0"],"extensions":{"saml_failure":false,"ip_allow_list_failure":true}, ...}
```

A repository that doesn't exist is a 404 on REST and the raw host, and `NOT_FOUND` in GraphQL. On a laptop, every read with
the token works.

`plumber-v1`:

- before the fix, exit 3: "missing right" for the action and for its tags. A finding in `aquasecurity/setup-trivy`, which
  `trivy-action` uses, is missing, and another one says that the source of `trivy-action` can't be verified;
- after the fix, the same findings and score as on a laptop.

Not covered: a private repository of such an organization, and an organization that requires SAML.

## Conclusion

An organization with an IP allow list refuses the job's token for its public repositories, on REST and in GraphQL. The
raw files and the list of refs stay readable without a token and without using the API quota.
