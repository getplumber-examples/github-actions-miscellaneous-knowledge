# Test 2026-12-02: pull_request_target policy

## Question

From 2026-12-02, GitHub blocks `pull_request_target` by default on public repositories that have no applicable
Actions event policy. Is this repository blocked, although it was created on 2026-10-30, after Actions policies
went GA on 2026-09-17? Does a repository policy that allows the event for one workflow file lift the block for
that file only?

## Setup

Two workflows on `main` (GitHub reads `pull_request_target` workflows from the default branch only). They run
only for pull requests into this branch:

- `.github/workflows/pull-request-target-policy-default.yml`: no policy targets it, so only the default rule decides.
- `.github/workflows/pull-request-target-policy-allowed.yml`: the repository policy
  `allow-pull-request-target-2026-12-02` (id 19364, active) targets this file only and allows
  `pull_request_target`, `pull_request`, `push` and `workflow_dispatch`.

Both jobs check out the pull request head into `pr/` and read only `pr/case.txt`. No step runs code from the pull
request and no secret is read.

On 2026-12-02, `GET repos/{owner}/{repo}/actions/policies` lists only policy 19364. The default rule isn't listed.

## How to run

- The two workflows above need [PR #29](https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/pull/29)
  merged into `main` first. Then open a pull request from a fork into this branch, changing `case.txt`.
- Without them, reopen fork PR [#21](https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/pull/21)
  into `test/2026-11-27-repository-name-condition`. It starts `repository-name-condition.yml` on `pull_request_target`, and
  the `workflow_run` chain through `repository-name-condition-trigger.yml` on `pull_request`. Close it again afterwards.
- To test with no enabled policy, set policy 19364 to `enforcement: disabled` for the run, then back to `active`.

## Expected

- `pull-request-target-policy-allowed.yml` runs and checks out the head commit.
- `pull-request-target-policy-default.yml` fails before any job runs, with an error annotation like
  "Event 'pull_request_target' is not allowed to trigger Actions workflows". If it runs instead, this repository
  isn't covered by the default rule, because it was created after GA.

## Result

### 2026-12-02, 15:15 UTC: not blocked

Policy 19364 disabled, so no enabled policy in the repository. Fork PR #21 reopened.

| Workflow | Event | Run | Ran | `case.txt` | `MY_OWN_SECRET` |
| -------- | ----- | --- | --- | ---------- | --------------- |
| `repository-name-condition.yml` | `pull_request_target` | [46912310164](https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/actions/runs/46912310164) | yes | `fork` | reachable |
| `repository-name-condition-workflow-run.yml` | `workflow_run` | [46912363392](https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/actions/runs/46912363392) | yes | `fork` | reachable |

In both runs `own-name` and `no-condition` ran, `head-repo` and `other-name` were skipped. No error annotation about
the event. The two workflows of this test were not on `main` yet, so they didn't run.

### 2026-12-02, 16:52 UTC: still not blocked

Same setup: policy 19364 disabled, fork PR #21 reopened. The policies API still lists only policy 19364.

| Workflow | Event | Run | Ran | `case.txt` | `MY_OWN_SECRET` |
| -------- | ----- | --- | --- | ---------- | --------------- |
| `repository-name-condition.yml` | `pull_request_target` | [46929436554](https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/actions/runs/46929436554) | yes | `fork` | reachable |
| `repository-name-condition-trigger.yml` | `pull_request` | [46929434259](https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/actions/runs/46929434259) | yes | | |

`own-name`, `context` and `no-condition` ran, `head-repo` and `other-name` were skipped. No error annotation about
the event. The `workflow_run` downstream started 18 minutes late
([46932215515](https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/actions/runs/46932215515), 17:10 UTC).
This run happened during a GitHub incident on Webhooks and Actions, opened at 16:26 UTC.

### 2026-12-02, 18:46 UTC: void

Same setup. No run started at all, not even the `pull_request` trigger, while githubstatus.com reported a major
Actions outage. Policy 19364 was set back to `active` and PR #21 closed after 13 minutes. The queued events ran
later anyway, at 19:05 UTC, after the policy was active again:
[46947146145](https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/actions/runs/46947146145)
(`pull_request_target`, success).

### 2026-12-03, 08:17 UTC: not blocked

Same setup, githubstatus.com all operational. The policies API still lists only policy 19364.

| Workflow | Event | Run | Ran | `case.txt` | `MY_OWN_SECRET` |
| -------- | ----- | --- | --- | ---------- | --------------- |
| `repository-name-condition.yml` | `pull_request_target` | [47065132228](https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/actions/runs/47065132228) | yes | `fork` | reachable |
| `repository-name-condition-trigger.yml` | `pull_request` | [47065131696](https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/actions/runs/47065131696) | yes | | |
| `repository-name-condition-workflow-run.yml` | `workflow_run` | [47065153393](https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/actions/runs/47065153393) | yes | | |

`own-name`, `context` and `no-condition` ran, `head-repo` and `other-name` were skipped. No error annotation about
the event.

### 2026-12-03, 10:13 UTC: the test's own workflows, not blocked

PR #29 merged into `main`. Policy 19364 active. Fork PR
[#30](https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/pull/30) from
`Exypte:pull-request-target-policy-fork` into this branch, adding `case.txt` = `fork`.

| Workflow | Policy | Run | Ran | `case.txt` |
| -------- | ------ | --- | --- | ---------- |
| `pull-request-target-policy-default.yml` | none | [47083802049](https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/actions/runs/47083802049) | yes | `fork` |
| `pull-request-target-policy-allowed.yml` | 19364 allows the event | [47083801651](https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/actions/runs/47083801651) | yes | `fork` |

No error annotation about the event. PR #30 closed afterwards.

## Conclusion

The default rule did not block `pull_request_target` from a fork here, on 2026-12-02 (15:15 and 16:52 UTC) or on
2026-12-03 (08:17 and 10:13 UTC). A file with no policy runs the same as the file the policy allows, so this run
can't tell whether the policy lifts the block. That needs a repository the default rule does block. GitHub may not have rolled it out yet, or it may not cover this repository (created 2026-10-30, after GA).
Run it again later.
The `workflow_run` chain is fed by `pull_request`, which the default rule never blocks, so it is expected to keep running.
