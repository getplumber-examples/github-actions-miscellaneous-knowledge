# Test 2026-12-27: branch protection with the default token

## Question

Can the default `GITHUB_TOKEN` of a workflow read what a branch protection rule enforces, through the GraphQL field
`Ref.refUpdateRule`? The REST endpoint for the rule needs the Administration read permission, which this token can't
have.

Context: Plumber reports a protected branch that allows force pushes or doesn't require code owner approval
(ISSUE-505). To decide, it needs these two settings from both the branch protection rule and the rulesets.

## Setup

One workflow, triggered on push to this branch, with three jobs:

| Job | Permissions | Reads |
| --- | --- | --- |
| `graphql-contents-read` | `contents: read` | `refUpdateRule`, `rules`, `rulesets` and one tag |
| `graphql-no-permission` | none | the same |
| `rest-contents-read` (comparison) | `contents: read` | `GET /repos/{repo}/branches/main/protection` |

The GraphQL jobs read three repositories:

- this one, whose `main` has a ruleset and no branch protection rule;
- `getplumber-examples/plumber-cli-e2e`, whose `main` has a branch protection rule that blocks force pushes;
- `nodejs/node`, whose `main` has a branch protection rule that allows them, plus rulesets.

## How to run

Push to this branch, or re-run the workflow from the Actions tab.

## Expected

- The GraphQL jobs succeed. `refUpdateRule` is null here, has `allowsForcePushes: false` on `plumber-cli-e2e` and
  `allowsForcePushes: true` on `nodejs/node`.
- The REST job fails: the token lacks the permission.

## Result

Not run yet.

## Conclusion

Not run yet.
