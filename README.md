# Test 2026-12-21: shell variables in a container image

## Question

Does GitHub Actions replace `$VAR` or `${VAR}` in `jobs.<id>.container` or in a `uses: docker://` step with the
value of an `env:` variable, the way GitLab does in `image:`? And can `${{ env.VAR }}` be used there instead?

Context: Plumber's `container.forbidden_tags` check folds `${VAR}` into `$VAR` in image names and in
`exempt_images`. That only matters if a GitHub job can run an image whose name holds a shell variable.

## Setup

One workflow per case, each triggered on push to this branch, with `env: REGISTRY: docker.io` at the top:

| Workflow | Image |
| --- | --- |
| `container-control.yml` (control) | `container: docker.io/library/alpine:3.20` |
| `container-braced-variable.yml` | `container: ${REGISTRY}/library/alpine:3.20` |
| `container-plain-variable.yml` | `container: $REGISTRY/library/alpine:3.20` |
| `container-env-expression.yml` | `container: ${{ env.REGISTRY }}/library/alpine:3.20` |
| `docker-step-braced-variable.yml` | step `uses: docker://${REGISTRY}/library/alpine:3.20` |

A job whose image runs writes the Alpine version to the job summary.

## How to run

Push to this branch, or re-run the workflows from the Actions tab.

## Expected

- The control runs.
- `${REGISTRY}` and `$REGISTRY` are not replaced: the runner passes the name as written to Docker, and the job fails
  before its first step with an invalid reference format.
- `${{ env.REGISTRY }}` is refused when the workflow is read: the `env` context isn't available in `container`.
- The `docker://` step fails the same way as the container.

## Result

Push of 02fe77f, one run per workflow:

| Workflow | Run | Outcome |
| --- | --- | --- |
| `container-control.yml` | [50696643417](https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/actions/runs/50696643417) | success: the image ran |
| `container-braced-variable.yml` | [50696643445](https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/actions/runs/50696643445) | failure in "Initialize containers" |
| `container-plain-variable.yml` | [50696643552](https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/actions/runs/50696643552) | failure in "Initialize containers" |
| `docker-step-braced-variable.yml` | [50696643362](https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/actions/runs/50696643362) | failure in the step's pull |
| `container-env-expression.yml` | [50696641721](https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/actions/runs/50696641721) | no job: "This run likely failed because of a workflow file issue." |

The runner passes the name as written to Docker. From the logs of the braced case:

```
##[command]/usr/bin/docker pull ${REGISTRY}/library/alpine:3.20
invalid reference format
##[warning]Docker pull failed with exit code 1, back off 1.365 seconds before retry.
```

The plain case logs `docker pull $REGISTRY/library/alpine:3.20` and the same `invalid reference format`, and so does
the `docker://` step (`Pull down action image '${REGISTRY}/library/alpine:3.20'`). Each retries, then fails.

The `${{ env.REGISTRY }}` workflow is refused before any job starts. The API gives no annotation for it, only the run
page's workflow file error.

## Conclusion

GitHub never replaces `$VAR` or `${VAR}` in a container image or a `docker://` step, and `env` can't be used there
through an expression either. A GitHub job whose image name holds a shell variable can't run, so a policy never needs
to fold or match such a name.
