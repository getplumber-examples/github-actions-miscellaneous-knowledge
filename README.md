# Test 2026-12-11: left operand of `&&` in `run:`

## Question

When an attacker-controlled field is the left operand of `&&`, as in the ternary `${{ F && 'a' || 'b' }}`,
can its text reach the script?

Context: [getplumber/plumber#630](https://github.com/getplumber/plumber/pull/630) (ISSUE-207 and ISSUE-209
false positives on expressions that cannot carry a payload). Follows
[test/2026-11-20-boolean-expressions](https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/tree/test/2026-11-20-boolean-expressions).

## Setup

[`.github/workflows/and-left-operand.yml`](.github/workflows/and-left-operand.yml), triggered on push to this
branch. Every step renders the same expression twice: inline, as `: ${{ <expr> }}` in the script, and through
`env: V`, to read the value safely. If the inline value carries `$(touch /tmp/injected)`, the shell runs it.

- `commit-message`: `F` = `github.event.head_commit.message`. The commit that pushed the workflow has the
  message `Test 2026-12-11: left operand of && $(touch /tmp/injected)`.
- `matrix-payloads`: the same forms with `F` = `matrix.payload`, over `''`, `/approve`,
  `$(touch /tmp/injected)`, `true`, `false`, `0`, `1`, `null`.
- `operand-leak` (control): forms where `F` is the last operand of an `&&` chain or an operand of `||`.

## How to run

Push to this branch (with the payload as the head commit message), or re-run the workflow from the Actions
tab.

## Expected

- `commit-message` and `matrix-payloads`: each form renders one of its literals, `true` / `false` or an empty
  string, and the payload never runs.
- `operand-leak`: every form renders the commit message and runs the payload.

## Result

Run: <https://github.com/getplumber-examples/github-actions-miscellaneous-knowledge/actions/runs/48749212225>,
all 10 jobs green.

99 evaluations of the safe forms (11 forms × 9 values). The payload never ran.

| Expression | commit message | `''` | the 7 other values |
| --- | --- | --- | --- |
| `F && 'a'` | `a` | *(empty)* | `a` |
| `F && 'a' \|\| 'b'` | `a` | `b` | `a` |
| `F && true` | `true` | *(empty)* | `true` |
| `F && F == 'x'` | `false` | *(empty)* | `false` |
| `F && 'a' && 'b'` | `b` | *(empty)* | `b` |
| `(F && 'a') \|\| 'b'` | `a` | `b` | `a` |
| `(F \|\| 'a') && 'b'` | `b` | `b` | `b` |
| `'a' && (F && 'b')` | `b` | *(empty)* | `b` |
| `toJSON(F) && 'a'` | `a` | `a` | `a` |
| `'' \|\| F && 'b'` | `b` | *(empty)* | `b` |
| `F && '' \|\| 'b'` | `b` | `b` | `b` |

Every control rendered the commit message and created `/tmp/injected`: `'a' && F`, `F && F`, `F && 'a' && F`,
`(F && 'a') && F`, `F || 'a' && 'b'`, `F && '' || F`, `'' || 'a' && F`, `(F || 'a') || 'b'`.

## Conclusion

`&&` returns its left operand only when that operand is falsy, and the only falsy string is the empty one, so
a field on the left of `&&` never carries text into `run:`. A field that is the last operand of an `&&` chain,
or an operand of `||` outside one, still does. `&&` binds tighter than `||`.
