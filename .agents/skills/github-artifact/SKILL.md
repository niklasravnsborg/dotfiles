---
name: github-artifact
description: Attach an HTML page, such as a report, mapping table or eval result, to a GitHub issue or pull request as an artifact. Use when asked to add a page or artifact to an issue or PR, or to update one.
---

# GitHub artifacts

Upload pages static, without scripts. Render a page that builds its content
with JavaScript first:

```sh
bun "$HOME/dotfiles/.agents/skills/github-artifact/scripts/render-static.ts" page.html page.static.html
```

Put tooltips in SVG `<title>` elements, and give scripts that measure layout
a fallback width, since `clientWidth` returns 0. Check that tables and charts
in the output aren't empty.

## Issues

```sh
gh issue artifact create <issue> 'page.static.html#<Name>'
gh issue artifact edit <issue> <number> --body-file page.static.html
```

Update with `edit`, which keeps the URL and the version history. Link the
artifact in a comment following the github-post skill.

## Pull requests

PRs use the `gh pr-artifact` extension. The issue endpoint
`issues/<pr>/artifacts` accepts PRs too, but GitHub never shows those
artifacts, so don't use `gh api` for this.

```sh
gh pr-artifact publish <pr> -R OWNER/REPO 'page.static.html#<Name>' --commit ''
gh pr-artifact list <pr> -R OWNER/REPO --commit all
```

`publish` creates the artifact or adds a version to your artifact with the
same name. By default a version belongs to the PR head and drops out of the
Artifacts tab after the next push. `--commit ''` keeps pages that describe
the whole PR, such as mappings, visible. Leave it out for results of one
commit, such as test or eval runs, and publish again after each push. The API
can't remove a commit later, so pick on the first publish. The tab shows the
artifacts, so a comment isn't needed.
