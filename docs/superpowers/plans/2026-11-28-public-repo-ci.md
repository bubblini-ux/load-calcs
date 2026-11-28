# Public Repository, CI Workflow, and Branch Protection Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Initialize the repository on `main`, add the GitHub Actions CI workflow (`.github/workflows/ci.yml`), push to a new public GitHub repository `bubblini-ux/load-calcs`, and configure branch protection on `main`.

**Architecture:** A single GitHub Actions workflow `.github/workflows/ci.yml` defines a fast `verify` job (`flutter pub get`, `flutter analyze`, `flutter test`) and a dependent `build-apk` job (`flutter build apk --release --dart-define=RELEASE_STAGE=5` + artifact upload). The public repository `bubblini-ux/load-calcs` enforces branch protection on `main` requiring the `verify` status check while keeping solo development unblocked (`required_approving_review_count: 0`, `enforce_admins: false`).

**Tech Stack:** Flutter (`stable`), GitHub Actions (`actions/checkout@v4`, `subosito/flutter-action@v2`, `actions/setup-java@v4`, `actions/upload-artifact@v4`), GitHub CLI (`gh`).

**Spec:** `docs/superpowers/specs/2026-11-28-public-repo-ci-design.md`

## Global Constraints

- Repository name: `bubblini-ux/load-calcs` (public)
- Default branch: `main`
- Flutter channel: `stable` (Dart `^3.14.0`, Java `17`)
- Excluded local files: `*.zip` (`nec_ci_workflow_flutter_starter.zip`) and `android/.kotlin/`
- Branch protection required check context: `verify`

## Review Focus

- Starter archive `nec_ci_workflow_flutter_starter.zip` or `android/.kotlin/` cache accidentally tracked by Git: `.gitignore` must ignore both before `git add .`, and `git status --ignored` must confirm they are ignored.
- Branch protection locking out a solo maintainer: `required_approving_review_count` must be `0` and `enforce_admins` must be `false`.
- Required status check name mismatch between `.github/workflows/ci.yml` and GitHub branch protection: the job name/id in `.github/workflows/ci.yml` must be `verify` so the status context matches `"verify"`.
- `build-apk` running when `verify` fails: `build-apk` must declare `needs: verify`.
- Force-push or accidental deletion of `main`: branch protection must set `allow_force_pushes: false` and `allow_deletions: false`.

---

### Task 1: Configure `.gitignore` and GitHub Actions CI Workflow (`.github/workflows/ci.yml`)

**Files:**
- Modify: `.gitignore`
- Create: `.github/workflows/ci.yml`

**Interfaces:**
- Consumes: `pubspec.yaml`, `README.md` (`--dart-define=RELEASE_STAGE=5`)
- Produces: `.github/workflows/ci.yml` with job `verify` (status check context `verify`) and job `build-apk` (artifact `nec-ci-workflow-stage5-apk`)

- [ ] **Step 1: Update `.gitignore` to exclude starter zip archives and `android/.kotlin/`**

Append to `.gitignore`:
```gitignore
# Local archives and Kotlin caches
*.zip
android/.kotlin/
```

- [ ] **Step 2: Create `.github/workflows/ci.yml`**

Create `.github/workflows/ci.yml`:
```yaml
name: CI

on:
  push:
    branches: [main]
  pull_request:
    branches: [main]
  workflow_dispatch:

jobs:
  verify:
    name: verify
    runs-on: ubuntu-latest
    steps:
      - name: Checkout repository
        uses: actions/checkout@v4

      - name: Set up Flutter
        uses: subosito/flutter-action@v2
        with:
          channel: stable
          cache: true

      - name: Install dependencies
        run: flutter pub get

      - name: Run static analysis
        run: flutter analyze

      - name: Run unit and widget tests
        run: flutter test

  build-apk:
    name: build-apk
    needs: verify
    runs-on: ubuntu-latest
    steps:
      - name: Checkout repository
        uses: actions/checkout@v4

      - name: Set up JDK 17
        uses: actions/setup-java@v4
        with:
          distribution: temurin
          java-version: '17'

      - name: Set up Flutter
        uses: subosito/flutter-action@v2
        with:
          channel: stable
          cache: true

      - name: Install dependencies
        run: flutter pub get

      - name: Build Stage 5 Release APK
        run: flutter build apk --release --dart-define=RELEASE_STAGE=5

      - name: Upload Release APK artifact
        uses: actions/upload-artifact@v4
        with:
          name: nec-ci-workflow-stage5-apk
          path: build/app/outputs/flutter-apk/app-release.apk
```

---

### Task 2: Initialize Git, Create Public Repo `bubblini-ux/load-calcs`, and Push `main`

**Files:**
- Modify: `.git/` (repository initialization)

**Interfaces:**
- Consumes: `.gitignore`, `.github/workflows/ci.yml` from Task 1
- Produces: Public GitHub repository `https://github.com/bubblini-ux/load-calcs` with branch `main` pushed

- [ ] **Step 1: Initialize Git repository on `main` and verify ignored files**

Run: `git init -b main && git status --short`
Expected: `nec_ci_workflow_flutter_starter.zip` and `android/.kotlin/` do NOT appear in untracked files.

- [ ] **Step 2: Commit project files to `main`**

Run:
```bash
git add .
git commit -m "feat: initial NEC 2023 CI workflow Flutter app and GitHub Actions CI"
```
Expected: Clean working tree on `main`.

- [ ] **Step 3: Create public GitHub repository `bubblini-ux/load-calcs` and push `main`**

Run:
```bash
gh repo create bubblini-ux/load-calcs --public --source=. --remote=origin --description "NEC 2023 Curriculum/Competency Instruction (CI) Flutter workflow app: Load Calculations, Feeders, OCPD, Grounding & Capstone" --push
```
Expected: Repository `https://github.com/bubblini-ux/load-calcs` created and `main` branch pushed to `origin`.

---

### Task 3: Configure Branch Protection on `main` and Verify CI Trigger

**Files:**
- None (GitHub API configuration on `bubblini-ux/load-calcs`)

**Interfaces:**
- Consumes: `bubblini-ux/load-calcs` `main` branch and `verify` status check from Tasks 1–2
- Produces: Active branch protection rule on `repos/bubblini-ux/load-calcs/branches/main/protection`

- [ ] **Step 1: Apply branch protection rules to `main` via `gh api`**

Run:
```bash
gh api --method PUT repos/bubblini-ux/load-calcs/branches/main/protection \
  --input - <<'EOF'
{
  "required_status_checks": {
    "strict": true,
    "contexts": ["verify"]
  },
  "enforce_admins": false,
  "required_pull_request_reviews": {
    "dismiss_stale_reviews": true,
    "require_code_owner_reviews": false,
    "required_approving_review_count": 0
  },
  "restrictions": null,
  "allow_force_pushes": false,
  "allow_deletions": false
}
EOF
```
Expected: JSON response showing `"contexts": ["verify"]`, `"strict": true`, `"enforce_admins": {"enabled": false}`, and `"required_approving_review_count": 0`.

- [ ] **Step 2: Verify branch protection and GitHub Actions workflow run status**

Run:
```bash
gh api repos/bubblini-ux/load-calcs/branches/main/protection --jq '{strict: .required_status_checks.strict, contexts: .required_status_checks.contexts, approvals: .required_pull_request_reviews.required_approving_review_count, enforce_admins: .enforce_admins.enabled, force_pushes: .allow_force_pushes.enabled, deletions: .allow_deletions.enabled}' && gh run list --repo bubblini-ux/load-calcs --limit 5
```
Expected: Branch protection JSON matches spec and `CI` workflow run appears in `gh run list`.

---

### Task 4: Reclaim Local Disk Space (~1.2 GB)

**Files:**
- Delete untracked build/cache artifacts: `build/`, `.dart_tool/`, `android/.gradle/`, `android/.kotlin/`, `nec_ci_workflow_flutter_starter.zip`

**Interfaces:**
- Consumes: Clean, pushed `main` branch on `origin` (`bubblini-ux/load-calcs`)
- Produces: Local directory reduced from `1.2G` to `~1M` with clean `git status`

- [ ] **Step 1: Remove local Flutter/Gradle build caches and starter zip**

Run:
```bash
rm -rf build .dart_tool android/.gradle android/.kotlin nec_ci_workflow_flutter_starter.zip
```
Expected: Command exits 0.

- [ ] **Step 2: Verify reclaimed disk space and clean git status**

Run:
```bash
du -sh . && git status --short
```
Expected: Total directory size around `~1M` (down from `1.2G`) and clean `git status`.

