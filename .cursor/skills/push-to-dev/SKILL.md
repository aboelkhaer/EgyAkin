---
name: push-to-dev
description: Commits the current EgyAkin changes and pushes them straight to the development branch. Use only when the user explicitly writes pushToDev, push-to-dev, or /push-to-dev.
---

# Push to dev

Run this only when the user explicitly writes `pushToDev`, `push-to-dev`, or `/push-to-dev`. That request is permission to commit and push to `development`.

1. Check the repository with `git status`, `git diff`, and `git log -8 --oneline`.
   - If the current branch is not `development`, stop and tell the user.
   - If a merge or rebase is in progress, stop and tell the user.
2. Stage the changes, leaving out:
   - The manual `baseUrl` switch in `lib/app/constants/api_end_point.dart`. Keep the committed `API_HOST` / `kReleaseMode` version on `development` and leave the manual switch in the working tree. If that file has other edits, stage only those. Include the manual switch only if the user asks for it.
   - Secrets: `.env`, `.p8`, `.p12`, `.jks`, `.keystore`, `key.properties`, service-account JSON, and credentials.
3. If anything is staged, commit it with a short message in the repository's style, such as `Patients: ...`. Use the message the user gave with the command when there is one.
4. Run `git fetch origin development`.
   - If `origin/development` has new commits, run `git pull --no-rebase --no-edit origin development`. If local changes block the pull, stash them, pull, and restore the stash.
   - On a conflict, stop and report it. Do not resolve it by discarding either side.
5. Run `git push origin development`. Never force push.
6. Confirm with `git status -sb` and report the pushed commit and anything left uncommitted.

If there is nothing to commit and nothing ahead of `origin/development`, say that `development` is already up to date.
