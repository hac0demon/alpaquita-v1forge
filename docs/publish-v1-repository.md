# Publish the x86-64-v1 APK repository

This adapts the Habr GitHub Actions + Cloudflare workflow to APK. Source recipes stay in the Alpaquita `aports` checkout and are mirrored on the [`package-sources-25-lts` branch](https://github.com/hac0demon/alpaquita-v1forge/tree/package-sources-25-lts). The signed `APKINDEX.tar.gz` and public key are served by Cloudflare Pages; each `.apk` is a GitHub Release asset. A small Cloudflare Worker redirects APK download requests to those release assets. Binary packages never enter Git history.

## Data flow

1. A scheduled or manually dispatched GitHub Actions job runs on an Alpaquita WSL self-hosted runner.
2. `scripts/sync-aports.sh` fetches the latest `25-lts` branch and rebases committed local package changes onto it. It refuses a dirty checkout and preserves a backup branch before rebasing.
3. `scripts/update-v1-repo.sh --outdated` rebuilds packages from `core/`, `universe/`, and `testing/` whose current recipe version is newer than the local x86-64-v1 APK repository.
4. The workflow uploads the portable repository APKs as assets in a versioned prerelease, copies the signed index and public key into the Pages artifact, and creates `pool-map.json` from the release's asset URLs.
5. Cloudflare Pages serves repository metadata. The Worker redirects each APK request through the map to the corresponding GitHub Release asset.

GitHub allows up to 1,000 release assets per release and requires each asset to be smaller than 2 GiB. Cloudflare Pages limits each deployed asset to 25 MiB, so it stores only indexes, the key, and the small download map. The APK payloads stay in Releases.

## One-time setup

1. Install a GitHub Actions self-hosted runner in the Alpaquita WSL distribution. Assign it the labels `linux`, `x64`, and `alpaquita-v1`. Keep the runner online for scheduled jobs.
2. In GitHub repository settings, enable Actions and grant the workflow permission to create releases and publish Pages deployments.
3. Create a Cloudflare Pages project named `alpaquita-v1forge` and enable the `workers.dev` hostname for the Worker.
4. Add the repository secrets `CLOUDFLARE_API_TOKEN` and `CLOUDFLARE_ACCOUNT_ID`. The API token needs permission to deploy Pages and Workers for the account.
5. Confirm that `/home/main/alpaquita-aports` is a clean Git checkout, its `origin` has the current Alpaquita `25-lts` branch, and local custom `testing` recipes are committed. The sync script stops if the tree has uncommitted work or if rebase conflicts occur; it retains `v1forge/pre-sync-*` as a recovery branch.
6. Confirm that the matching private signing key is at `/home/main/.abuild/main-6a4df669.rsa` and the public key is beside it. The private key stays on the WSL runner and is never uploaded.
7. Set client repositories to the Worker URL shown after deployment, for example:

   ```text
   https://<worker-name>.<account-subdomain>.workers.dev/portable
   ```

   Install the published public key under `/etc/apk/keys/` before running `apk update` and `apk upgrade`.

Run the workflow once manually from the Actions tab to validate the build, release, index, redirect, and client install paths before relying on its daily schedule.

## Important boundary

This workflow updates and republishes packages already tracked in the x86-64-v1 repository. It does not rebuild the entire `core/`, `universe/`, and `testing/` world; the full toolchain and dependency-ordered world rebuild described in `testing-legacy-x86_64/README.md` is a separate, much larger project.
