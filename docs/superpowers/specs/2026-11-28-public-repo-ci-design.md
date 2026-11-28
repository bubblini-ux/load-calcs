# Public Repository, CI Workflow, and Branch Protection Design (`bubblini-ux/load-calcs`)

## Intent & Why
Publish the `nec_ci_workflow` Flutter application to a public GitHub repository (`bubblini-ux/load-calcs`) with automated continuous integration (`flutter analyze`, `flutter test`, and a Stage-5 APK build) and branch protection on `main` so regressions cannot land without passing CI.

## Goals, Non-Goals & Anti-Goals
- **Goals**:
  - Cleanly initialize Git in `/data/data/com.termux/files/home/load-calcs` (excluding local caches like `android/.kotlin/` and `nec_ci_workflow_flutter_starter.zip`).
  - Create the public GitHub repository `bubblini-ux/load-calcs` and push `main`.
  - Add `.github/workflows/ci.yml` running `verify` (`flutter pub get`, `flutter analyze`, `flutter test`) and `build-apk` (`flutter build apk --release --dart-define=RELEASE_STAGE=5` + artifact upload).
  - Configure GitHub branch protection on `main` requiring the `verify` status check to pass and blocking force-pushes and branch deletion.
- **Non-Goals**:
  - Play Store deployment or custom release keystore signing.
  - 5-stage matrix builds on every commit.
- **Anti-Goals**:
  - Locking the solo repository owner out of merging PRs by requiring approvals from a second GitHub user.

## Constraints
- Flutter `stable` channel (Flutter >= 3.47.0 / 3.50.x, Dart ^3.14.0, Java 17).
- Must use authenticated `gh` CLI (`bubblini-ux`, which has `repo` and `workflow` scopes).

## Approaches Considered
1. **Approach A (Chosen): Fast CI (`verify`) + Single Stage-5 APK job (`build-apk`) + Solo-Friendly Branch Protection**
   - Splits `verify` (fast required check) and `build-apk` (dependent Android build check with downloadable APK artifact). Protects `main` with required status checks (`verify`), PR requirement with 0 required extra reviewer approvals, and no force-pushes/deletions.
2. **Approach B: `analyze` + `test` Only**
   - Faster (~1 min), but misses Android/Gradle build breakage and produces no APK artifact.
3. **Approach C: 5-Stage Matrix CI + Admin-Enforced Multi-Reviewer Approvals**
   - 5x redundant Gradle builds per push and blocks a solo maintainer from merging without a second account.

## Design Specification
1. **`.gitignore` Update**:
   - Ignore `*.zip` (`nec_ci_workflow_flutter_starter.zip`) and `android/.kotlin/`.
2. **GitHub Actions Workflow (`.github/workflows/ci.yml`)**:
   - Triggers: `push` to `main`, `pull_request` to `main`, and `workflow_dispatch`.
   - Job `verify` (`ubuntu-latest`):
     - `actions/checkout@v4`
     - `subosito/flutter-action@v2` (`channel: stable`, `cache: true`)
     - `flutter pub get`
     - `flutter analyze`
     - `flutter test`
   - Job `build-apk` (`ubuntu-latest`, `needs: verify`):
     - `actions/checkout@v4`
     - `actions/setup-java@v4` (`distribution: temurin`, `java-version: 17`)
     - `subosito/flutter-action@v2` (`channel: stable`, `cache: true`)
     - `flutter pub get`
     - `flutter build apk --release --dart-define=RELEASE_STAGE=5`
     - `actions/upload-artifact@v4` uploading `build/app/outputs/flutter-apk/app-release.apk` as `nec-ci-workflow-stage5-apk`.
3. **Repository & Branch Protection (`bubblini-ux/load-calcs`)**:
   - Initialize local Git repo on branch `main`, commit project files, create public repo `bubblini-ux/load-calcs` via `gh repo create`, and push `main`.
   - Apply branch protection to `main` via `gh api repos/bubblini-ux/load-calcs/branches/main/protection`:
     - `required_status_checks`: `strict: true`, `contexts: ["verify"]`
     - `enforce_admins`: `false` (allows repo owner emergency bypass while protecting normal workflow)
     - `required_pull_request_reviews`: `required_approving_review_count: 0`, `dismiss_stale_reviews: true`
     - `allow_force_pushes`: `false`, `allow_deletions`: `false`
