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

Pending.

## Conclusion

Pending.
