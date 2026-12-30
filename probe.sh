#!/usr/bin/env bash
# Asks GitHub for the same public repository with and without the job's token.
set -u
REPO=aquasecurity/trivy-action
SHA=ed142fd0673e97e23eac54620cfb913e5ce36c25
API=https://api.github.com
RAW=https://raw.githubusercontent.com

ask() {
  local label=$1; shift
  local code
  code=$(curl -s -o body -D headers -w '%{http_code}' "$@")
  echo "### $label: $code"
  grep -iE '^(x-ratelimit-(limit|remaining|resource)|retry-after|x-github-sso):' headers | tr -d '\r'
  head -c 700 body | tr '\n' ' '
  echo
}

both() {
  local label=$1 url=$2; shift 2
  ask "$label, token" -H "Authorization: token $GH_TOKEN" "$@" "$url"
  ask "$label, no token" "$@" "$url"
}

both "REST repository" "$API/repos/$REPO"
both "REST commit" "$API/repos/$REPO/commits/$SHA"
both "REST contents, raw" "$API/repos/$REPO/contents/action.yaml?ref=$SHA" -H 'Accept: application/vnd.github.raw'
both "REST tags" "$API/repos/$REPO/tags?per_page=1"
both "REST release by tag" "$API/repos/$REPO/releases/tags/v0.36.0"
both "REST missing repository" "$API/repos/$REPO-missing"
both "raw file at a commit" "$RAW/$REPO/$SHA/action.yaml"
both "raw file at a tag" "$RAW/$REPO/refs/tags/v0.36.0/action.yaml"
both "raw missing file" "$RAW/$REPO/$SHA/action.yml"
both "raw missing repository" "$RAW/$REPO-missing/$SHA/action.yml"

QUERY='query {
  r0: repository(owner:"aquasecurity",name:"trivy-action") { commit: object(expression:"'$SHA'^{commit}") { oid } isArchived stargazerCount }
  a0: securityVulnerabilities(ecosystem:ACTIONS,package:"aquasecurity/trivy-action",first:1) { nodes { advisory { ghsaId } } }
  r1: repository(owner:"actions",name:"checkout") { commit: object(expression:"v6^{commit}") { oid } stargazerCount }
  r2: repository(owner:"aquasecurity",name:"trivy-action-missing") { stargazerCount }
}'
jq -n --arg query "$QUERY" '{query: $query}' > query.json
ask "GraphQL, token" -H "Authorization: token $GH_TOKEN" -d @query.json "$API/graphql"
cat body; echo
ask "GraphQL, no token" -d @query.json "$API/graphql"

echo "### git ls-remote, token"
git -c "http.extraHeader=Authorization: Basic $(printf 'x-access-token:%s' "$GH_TOKEN" | base64 -w0)" ls-remote "https://github.com/$REPO" > refs-token 2> refs-error
echo "exit $?, $(wc -l < refs-token) refs"; cat refs-error
echo "### git ls-remote, no token"
GIT_TERMINAL_PROMPT=0 git ls-remote "https://github.com/$REPO" > refs 2> refs-error
echo "exit $?, $(wc -l < refs) refs"; cat refs-error; grep "$SHA" refs
echo "### git ls-remote of a missing repository, no token"
GIT_TERMINAL_PROMPT=0 git ls-remote "https://github.com/$REPO-missing"; echo "exit $?"
