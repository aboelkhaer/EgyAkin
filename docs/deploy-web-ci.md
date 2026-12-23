# Deploying Flutter web from GitHub Actions

`.github/workflows/deploy-web.yml` builds the web app and uploads it to Hostinger with `scripts/deploy_web.sh`. It never runs on push: someone starts it from the Actions tab.

| Environment | Branch | Site | API |
|---|---|---|---|
| `dev` | `development` | https://test.egyakin.com/app/ | test.egyakin.com |
| `production` | `main` | https://egyakin.com/app/ | api.egyakin.com |

The app is built with `flutter build web --wasm --base-href /app/`. That output contains two builds, and `flutter_bootstrap.js` picks one in the browser:

| Browser | Build | Renderer |
|---|---|---|
| Chrome and Edge | `main.dart.wasm` + `main.dart.mjs` | skwasm |
| Safari and Firefox | `main.dart.js` | CanvasKit |

Flutter's default allow-list turns Wasm off for Safari and Firefox, so those browsers keep the JavaScript build. No extra flag is required for that fallback.

Skwasm uses one thread unless the response is cross-origin isolated. Multi-threading needs these headers on the document:

```
Cross-Origin-Opener-Policy: same-origin
Cross-Origin-Embedder-Policy: credentialless
```

`scripts/deploy_web.sh` does not send them. Google Sign-In and Sign in with Apple open popups, and `Cross-Origin-Opener-Policy: same-origin` severs `window.opener`, which those popups use to return the credential. The page also loads Apple's JS and PostHog from other origins. `credentialless` is the more permissive embedder policy, and it still requires the opener policy above for `SharedArrayBuffer`. Until sign-in is checked against those headers (or moved to a redirect), Chromium runs skwasm single-threaded. The engine prints a console warning in that mode; the app still starts.

The server must send the module as `application/wasm` and the loader as JavaScript. The generated `.htaccess` sets both, and the script ends with an error if the module arrives with another type: Chrome and Edge then cannot start the app (Hostinger sends `.wasm` as `text/plain` when nothing sets it).

The generated `.htaccess` also carries the security headers. No other site may show the app in a frame. The full `Content-Security-Policy` is sent as report-only: violations appear in the browser's console and nothing is blocked. When sign-in with Google and Apple, chat, voice notes and pictures show no violation there, deploy with `CSP_ENFORCE=1` to turn it on. A new outside script or font host has to be added to the list in the script.

Hostinger does not compress `application/wasm`, and ignores a compression line in `.htaccess`. So the script also uploads `main.dart.<hash>.wasm.pack`, a gzip copy (about 3.5 MB instead of 10), and `web/flutter_bootstrap.js` unpacks it in the browser. When the copy cannot be used, the browser loads the full module.

Code that runs on the web must work in both builds:

- JavaScript numbers read through `dart:js_interop` arrive as `double`, and `identical()` is never true for two reads of one JavaScript object (use `strictEquals`).
- A package that picks its web code with `dart.library.html` or `dart.library.js` gets its fallback in the Wasm build. The `image` package is one: it cannot decode a JPEG or PNG there, so web code uses `browserJpeg`.

`flutter test --platform chrome --wasm test/web` checks these (leave `--wasm` out for the JavaScript build). A plain `flutter test` skips them.

The app is built with `--base-href /app/`. The files still go to `future-web-app/dev` and `future-web-app/prod`; a symlink named `app` in each site's document root points at that folder. The old addresses (app-dev.egyakin.com and app.egyakin.com) serve the same folder, and the uploaded `.htaccess` redirects them to `/app/` with a 301. The script refuses to deploy until `<site>/app/manifest.json` answers, so the symlink must be in place first (`SKIP_APP_PATH_CHECK=1` skips that check).

To run it: **Actions → Deploy web → Run workflow**, choose the branch in "Use workflow from", choose the environment, then **Run workflow**. A production run waits until a required reviewer approves it.

The run fails early if the branch does not match the environment. `deploy_web.sh` also refuses if the checkout differs from the branch on GitHub.

GitHub only lists a manual workflow once the file is on the default branch (`main`). It must also be on the branch you run it from.

## How the run connects

The workflow writes an SSH config entry named `hostinger`, the same alias the script uses on a developer's Mac. It fills that entry from the environment's secrets. Host key checking stays on and uses the pinned `known_hosts` line. The key file is deleted at the end of the run.

Each environment has its own SSH key. On the server, `authorized_keys` locks each key to `rrsync`, write-only, inside that environment's folder. So a key cannot open a shell, cannot read files, and cannot touch the Laravel apps or the other environment. The workflow sets `DEPLOY_REMOTE_DIR=.` because, under `rrsync`, paths are relative to that locked folder.

## One-time server setup

These steps need the server's existing admin SSH access. `rrsync` is not installed on the server, but `python3` is, so install the script from rsync's own repository at the server's rsync version (3.2.7):

```bash
mkdir -p ~/bin
curl -fsSL https://raw.githubusercontent.com/RsyncProject/rsync/v3.2.7/support/rrsync -o ~/bin/rrsync
sha256sum ~/bin/rrsync   # expect cb46c1bf89c25e1193eb16e9201405bc0e39d2c2d03bff42d3cee86ef15e3050
chmod 700 ~/bin/rrsync
echo "$HOME"             # needed for the absolute paths below
```

On your own computer, create one key per environment, with no passphrase:

```bash
ssh-keygen -t ed25519 -N "" -C "gha-deploy-web-dev"  -f ~/.ssh/egyakin_web_dev
ssh-keygen -t ed25519 -N "" -C "gha-deploy-web-prod" -f ~/.ssh/egyakin_web_prod
```

Append one line per key to `~/.ssh/authorized_keys` on the server. Replace `<HOME>` with the output of `echo "$HOME"`, and put the matching `.pub` content at the end of each line:

```
command="<HOME>/bin/rrsync -wo <HOME>/domains/egyakin.com/future-web-app/dev",restrict ssh-ed25519 AAAA... gha-deploy-web-dev
command="<HOME>/bin/rrsync -wo <HOME>/domains/egyakin.com/future-web-app/prod",restrict ssh-ed25519 AAAA... gha-deploy-web-prod
```

`restrict` turns off port, agent and X11 forwarding and the terminal. Leave the existing admin key line as it is.

Check each key from your computer. The first command must fail. The second is a dry run (nothing changes) from a folder with a local web build, and it must list files without an error:

```bash
ssh -i ~/.ssh/egyakin_web_dev -p <PORT> <USER>@<HOST> 'ls'
rsync -n -av --delete -e "ssh -i ~/.ssh/egyakin_web_dev -p <PORT>" build/web/ <USER>@<HOST>:./
```

## GitHub settings

These settings need **admin** on the repository.

1. **Settings → Environments → New environment**, and create `dev` and `production`.
2. In `production`:
   - Deployment branches and tags: **Selected branches**, and add `main`.
   - Required reviewers: add Mohamed, and tick **Prevent self-review**.
3. In `dev`: Deployment branches: **Selected branches**, and add `development`.
4. In each environment, add these **environment secrets**. Use the same names in both, and each environment's own key:

| Secret | Value |
|---|---|
| `DEPLOY_SSH_KEY` | The whole private key file (`~/.ssh/egyakin_web_dev` or `~/.ssh/egyakin_web_prod`) |
| `DEPLOY_SSH_HOST` | Server IP |
| `DEPLOY_SSH_PORT` | SSH port |
| `DEPLOY_SSH_USER` | SSH user |
| `DEPLOY_SSH_KNOWN_HOSTS` | The output of `ssh-keygen -F '[<HOST>]:<PORT>'`, run on a computer that already trusts the server. Do not copy it from a fresh `ssh-keyscan` |

5. **Settings → Branches**: protect `main` with a required pull request review. Add a `CODEOWNERS` file that names Mohamed as owner of `.github/` and `scripts/deploy_web.sh`, and require code-owner review, so the workflow cannot be changed on `main` without him.
6. After you add the secrets, delete the private key files from your computer, or keep them only in a password manager.

## What the secrets do and do not protect

- Nobody can read a secret's value in GitHub's settings, and run logs mask it.
- Anyone who can push to a branch that an environment allows can edit the workflow on that branch and print the key. For `dev`, that means anyone who can push to `development`. The server-side lock above is what limits the damage: that key can only overwrite the `dev` web folder.
- Production is also gated by the required reviewer. Before approving a run, check that it comes from `main` and that the workflow file has not changed.
- A repository **owner** or admin can change every setting above. On a personal-account repository, the owner always has admin. So the secrets are hidden from the Flutter developer only if that developer is not an admin of the repository.
- The repository is public, so run logs are public. The workflow never prints the host, user or key, and it must stay that way.

## Rotating or revoking a key

Delete that key's line from the server's `authorized_keys`, which takes effect at once. Then create a new key and update `DEPLOY_SSH_KEY` in that environment.
