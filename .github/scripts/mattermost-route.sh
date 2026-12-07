#!/usr/bin/env bash
# Decides which Mattermost channels get a GitHub event. Prints two lines for $GITHUB_OUTPUT:
#
#   doc=true|false   the doc-alerts channel (ZHOOK_URL_DOC_NOTIFICATIONS)
#   dev=true|false   the dev channel (ZHOOK_URL_DEV_NOTIFICATIONS)
#
# Why
#   ziti-doc events interest two audiences. Doc writers want the review traffic: comments, reviews, and PRs that change
#   docusaurus/. Developers want what touches the code around the docs: new issues, releases, pushes, and PRs outside
#   docusaurus/. Two workflows used to do this, one per channel, so every comment ran twice and the filters drifted
#   apart. One workflow now runs once per event, and this script holds all of the routing in one place.
#
#   The preview bots (netfoundry-preview[bot], vercel[bot]) are the noisiest senders. Each one posts a Building comment,
#   edits it as the deploy runs, and deletes it when the PR closes. Only the final Ready edit is worth a post.
#
# How
#   .github/workflows/mattermost.yml runs this script first and writes its output to $GITHUB_OUTPUT. The workflow then
#   gives ziti-mattermost-action-py one webhook URL per line: the doc-alerts URL when doc=true, and the dev URL when
#   dev=true. A line for a channel set to false is blank, and the action skips blank lines. When both are false, the
#   workflow skips the action step.
#
#   The action has its own filters on top of this script. It skips unapproved reviews, a preview bot's Building or
#   Ignored comments, and issue events other than opened, closed, and reopened. See the README in
#   openziti/ziti-mattermost-action-py.
#
# Usage: mattermost-route.sh <event-name> <event-json-path>
#
# Pull requests look up their changed files with gh, which needs GH_TOKEN in CI. To try one locally:
#   gh api repos/openziti/ziti-doc/pulls/1385 | jq '{action: "opened", pull_request: .}' > pr.json
#   .github/scripts/mattermost-route.sh pull_request pr.json
set -euo pipefail

if [[ $# -ne 2 ]]; then
  echo "usage: $0 <event-name> <event-json-path>" >&2
  exit 2
fi
event=$1
json=$2
action=$(jq -r '.action // ""' "$json")

doc=false
dev=false

case "$event" in
  release | workflow_dispatch)
    doc=true
    dev=true
    ;;

  issues)
    doc=true
    [[ $action == opened ]] && dev=true
    ;;

  pull_request_review | pull_request_review_comment)
    doc=true
    ;;

  issue_comment)
    doc=true
    # A preview bot edits its comment while a deploy runs, then deletes it when the PR closes.
    # Post only its Ready edit.
    sender=$(jq -r '.sender.login' "$json")
    body=$(jq -r '.comment.body' "$json")
    if [[ $sender == "netfoundry-preview[bot]" || $sender == "vercel[bot]" ]]; then
      [[ $action == deleted ]] && doc=false
      [[ $action == edited && $body != *Ready* ]] && doc=false
    fi
    ;;

  pull_request)
    # Docs changes go to doc-alerts. Other changes go to dev, but only when the PR opens or reopens.
    files=$(gh api --paginate "$(jq -r '.pull_request.url' "$json")/files" --jq '.[].filename')
    grep -q '^docusaurus/' <<<"$files" && doc=true
    if [[ $action == opened || $action == reopened ]]; then
      grep -qv '^docusaurus/' <<<"$files" && dev=true
    fi
    ;;

  push | fork | watch)
    # The workflow's push trigger already skips pushes that change only docusaurus/.
    dev=true
    ;;
esac

echo "doc=$doc"
echo "dev=$dev"
