# Releasing

## Branches

| Branch | Purpose |
|---|---|
| `staging` | Integration branch. Work branches are merged here |
| `main` | Released code. Only updated by merging `staging` through a pull request (merge commits only) |

## Repository setup

The release automation expects these GitHub settings:

- **Settings → Actions → General → Workflow permissions**: "Allow GitHub Actions to create and approve pull requests" is on. Without it, the Release to main and sync pull requests can't be opened.
- **Rules for `main`**: no deletion or force pushes, changes only through pull requests, merge commits only, and the `test` and `check-version` checks are required. Those checks come from the runs for the commit, so they can't tell which branch a pull request comes from: only merge pull requests from `staging` into `main` (the `only-from-staging` check fails for any other branch, but it is not required: on the Release to main pull request opened by GitHub Actions it only runs once someone approves the workflows or a person changes the pull request (a push to `staging`, an edit, reopening it), and a required check would block the merge until then).
- **Rules for `staging`**: no deletion or force pushes.
- **Settings → General → Pull Requests**: "Automatically delete head branches" is off, so `staging` survives the release merge. (The `staging` rule also protects it.)

## Day-to-day work

Branch off `staging` with a name that says what the change is (for example `feature/timer-menu` or `fix/wake-recheck`).

```sh
git switch staging
git pull
git switch -c feature/xxx
# make changes and commit
git push -u origin feature/xxx
gh pr create --base staging --title "What this does" --body ""
```

The tests run on the pull request. Merge it once they pass (squash or merge commit are both fine).

Whenever `staging` changes, GitHub Actions opens a `staging` → `main` pull request called "Release to main" (unless one is already open). It can stay open until you are ready to release. Its `check-version` check stays red until the version is bumped; that is expected.

## Making a release

### 1. Bump the version

Versions follow [Semantic Versioning](https://semver.org): `MAJOR.MINOR.PATCH`, always three numbers.

On a work branch (for example `release/1.1.0`), set both of these keys in `Resources/Info.plist` to the new version, then merge it into `staging` through a pull request. They must match, or the version check fails.

```xml
<key>CFBundleShortVersionString</key><string>1.0.0</string>
<key>CFBundleVersion</key><string>1.0.0</string>
```

- Bug fixes only: bump PATCH (`1.0.0` → `1.0.1`)
- New features that keep existing behavior: bump MINOR and reset PATCH (`1.0.1` → `1.1.0`)
- Changes that break existing behavior: bump MAJOR and reset the rest (`1.1.0` → `2.0.0`)

### 2. Check the Release to main pull request

The `staging` → `main` pull request "Release to main" is already open (it was opened when `staging` changed). If it is missing, open it yourself:

```sh
gh pr create --base main --head staging --title "Release to main" --body ""
```

Wait until both checks pass:

- `test`: the tests
- `check-version`: the version can be released (fails if it is not `MAJOR.MINOR.PATCH`, the two keys differ, was already released (a `v<version>` tag exists), or is older than the latest release)

If `check-version` fails, go back to step 1.

The required checks come from the runs for the push to `staging`. Because GitHub Actions opened this pull request, its own `Test` and `Release` runs may wait for approval: a "workflows awaiting approval" box with an **Approve workflows to run** button. Approving is optional but recommended: it adds `only-from-staging`, which confirms the pull request comes from `staging`, and runs `test` once more on the pull request. If you approve, wait until those runs are green too. The approved `test` runs on the result of merging into `main`, so it can fail where the push run passed: it then turns the required `test` red. Re-run it if the failure was flaky; otherwise fix the cause (for example, merge a pending sync pull request first).

### 3. Merge it

Merge with **Create a merge commit**. After the merge, GitHub Actions:

1. runs the tests again
2. creates the `v<version>` tag and GitHub Release, with `KeepAwake.dmg` and install instructions attached
3. opens a main → staging pull request, "Sync main into staging"
4. checks the open Release to main pull request (if any) again, now that the new tag exists

These runs start on their own, without approval, because a person merged the pull request. The release is done when the `Release` workflow is green in the Actions tab. Wait for it before merging the next release: until the tag exists, the next release pull request can still pass `check-version` with the same version.

### 4. Merge the sync pull request

Merge "Sync main into staging" with **Create a merge commit** (not squash or rebase). Its `Test` run may wait for approval, as GitHub Actions opened it; approving it is optional, because it only brings back the merge commit that was already tested. Then update your local `staging`:

```sh
git switch staging
git pull
```

## Troubleshooting

- **The tests failed after the merge and no tag was created**: open the failed `Release` run in the Actions tab and fix the cause. If it was a flaky failure, use "Re-run failed jobs"; the tag and release are created when it passes. If only the `release` job failed and the run is older than the artifact retention (90 days at most), use "Re-run all jobs" instead: the DMG artifact from the tests has expired and is built again.
- **The release failed because `v<version>` already exists for another commit, or is older than the latest release** (for example, a newer version was released before a failed run was re-run): re-running fails the same way. Bump the version on a work branch, merge it into `staging`, and merge the next release pull request.
- **No Release to main pull request was opened**: check the `Release PR` run for the latest push to `staging`. It is skipped when `staging` has no file changes against `main`.
- **The `Release` run after the merge is waiting for approval**: click **Approve workflows to run** on it. (With v1.0.0 it started on its own, because a person merged the pull request.)
- **No sync pull request was opened**: the sync pull request is only opened after the release succeeds. If the `Release` run failed, fix that first.
- **Opening the sync pull request failed**: check the `sync` job of the `Release` run. To open it by hand: `gh pr create --base staging --head main --title "Sync main into staging" --body ""`
