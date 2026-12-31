# Review events from a fork

**Question.** On a pull request that comes from a fork, do `pull_request_review` and `pull_request_review_comment` give the run a repository secret or a write token?

**Setup.** [`review-events.yml`](.github/workflows/review-events.yml) runs on both events and on `pull_request`, and asks for `contents: write`. It says whether a repository secret is empty and whether the token can create a blob. A pull request from a fork and one from this repository each get a review with a comment on a line.

**Expected.** Nothing for the fork, as [GitHub's documentation](https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows) says. The secret and a write token for the same repository.

**Result.** Pending.
