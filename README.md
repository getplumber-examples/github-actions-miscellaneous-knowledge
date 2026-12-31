# Review events from a fork

**Question.** On a pull request that comes from a fork, do `pull_request_review` and `pull_request_review_comment` give the run a repository secret or a write token?

**Setup.** [`review-events.yml`](.github/workflows/review-events.yml) runs on both events and on `pull_request`, and asks for `contents: write`. It says whether a repository secret is empty and whether the token can create a blob. A pull request from a fork and one from this repository each get a review with a comment on a line.

**Expected.** Nothing for the fork, as [GitHub's documentation](https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows) says. The secret and a write token for the same repository.

**Result.** A run from the fork gets no secret and a read-only token, on the three events. The same workflow from this repository gets both.

| Event | From the fork ([#41](https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/pull/41)) | From this repository ([#42](https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/pull/42)) |
| --- | --- | --- |
| `pull_request` | [secret empty, token read-only](https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/actions/runs/52971500819) | [secret present, token write](https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/actions/runs/52971504405) |
| `pull_request_review` | [secret empty, token read-only](https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/actions/runs/52971622155) | [secret present, token write](https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/actions/runs/52971624330) |
| `pull_request_review_comment` | [secret empty, token read-only](https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/actions/runs/52971622406) | [secret present, token write](https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/actions/runs/52971624249) |

**Conclusion.** Both review events treat a fork as `pull_request` does. A workflow that checks out the pull request on them runs the fork's code with nothing to steal from the repository.
