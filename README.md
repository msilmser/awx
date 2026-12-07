# fork-sync

This branch only holds the workflow that keeps this fork's `devel` identical to
[ansible/awx](https://github.com/ansible/awx) `devel`. It is the fork's default
branch because GitHub only runs scheduled workflows from the default branch, and
keeping it separate means `devel` stays an exact mirror and upstream's own
scheduled workflows don't run here.

Work from `devel` (or branch from `upstream/devel`), not from this branch.

- Runs daily at 09:17 UTC, or on demand from the Actions tab ("Sync devel from ansible/awx").
- Fast-forward only. If `devel` has fork-only commits, the run fails and lists
  them; re-run with `force` checked to reset `devel` to upstream.
- Add a `FORK_SYNC_TOKEN` secret (fine-grained PAT on this repo with
  Contents: read/write and Workflows: read/write). Without it, syncs that include
  upstream changes to `.github/workflows` are rejected by GitHub.
