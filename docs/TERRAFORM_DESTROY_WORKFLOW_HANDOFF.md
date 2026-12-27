# Terraform Destroy Workflow Handoff

**Repository:** `sadaf-jamal-au27/new-git-practice`
**Default branch:** `master`
**Last verified:** 2026-12-27

This document records the production safeguards configured for the manual
Terraform destroy workflow, the proposed workflow implementation, and the
remaining setup needed before it can run.

## Current status

- Pull request [#20](https://github.com/sadaf-jamal-au27/new-git-practice/pull/20)
  is open from `feature/harden-destroy-workflow` to `master`.
- Reviewer `@neha-khobragade` was requested. The `Terraform` PR check passed.
- The workflow changes are **not active on `master` until PR #20 is approved
  and merged**.
- The GitHub repository protections described below are already configured.
- The repository currently has `WIF_PROVIDER` and `TF_SA` variables. It does
  **not** yet have the required `TF_PLAN_SA` variable.
- YAML syntax validation passed. `actionlint` was not installed.

## Files changed

- `.github/workflows/destroy.yml`: plan-first destroy workflow; applies the
  saved plan only after GitHub Environment approval.
- `.github/CODEOWNERS`: requires `@neha-khobragade` review for workflow changes.
- `.gitignore` was not changed. It already ignores `*.tfplan`, including local
  Terraform plan files. The workflow YAML itself must remain version-controlled.

## Complete workflow

```yaml
name: Terraform Destroy (manual)

on:
  workflow_dispatch:
    inputs:
      environment:
        description: "Environment to destroy"
        type: choice
        required: true
        options:
          - dev
          - qa
          - test
          - prod
      module:
        description: "Module to destroy"
        type: choice
        required: true
        options:
          - cloud_storage
      confirm:
        description: "Type destroy to confirm"
        type: string
        required: true

permissions:
  contents: read
  id-token: write

concurrency:
  group: terraform-destroy-${{ github.event.inputs.environment }}-${{ github.event.inputs.module }}
  cancel-in-progress: false

jobs:
  plan-destroy:
    name: Create destroy plan
    runs-on: ubuntu-latest
    steps:
      - name: Require the default branch
        if: ${{ github.ref != format('refs/heads/{0}', github.event.repository.default_branch) }}
        run: |
          echo "::error::Run this workflow from the repository's default branch."
          exit 1

      - name: Validate destroy confirmation
        if: ${{ github.event.inputs.confirm != 'destroy' }}
        run: |
          echo "::error::Confirmation must be exactly 'destroy'."
          exit 1

      - name: Require a read-only GCP plan account
        if: ${{ vars.TF_PLAN_SA == '' }}
        run: |
          echo "::error::Set the TF_PLAN_SA repository variable to a read-only GCP service account."
          exit 1

      - name: Checkout code
        uses: actions/checkout@11d5960a326750d5838078e36cf38b85af677262 # v4
        with:
          persist-credentials: false

      - name: Set up Terraform
        uses: hashicorp/setup-terraform@b9cd54a3c349d3f38e8881555d616ced269862dd # v3
        with:
          terraform_version: 1.9.8

      - name: Authenticate to GCP with read-only plan account
        uses: google-github-actions/auth@c200f3691d83b41bf9bbd8638997a462592937ed # v2
        with:
          workload_identity_provider: ${{ vars.WIF_PROVIDER }}
          service_account: ${{ vars.TF_PLAN_SA }}

      - name: Terraform Init
        working-directory: modules/${{ github.event.inputs.module }}
        run: terraform init -backend-config=../../environment/${{ github.event.inputs.environment }}/${{ github.event.inputs.module }}.hcl

      - name: Create and display destroy plan
        working-directory: modules/${{ github.event.inputs.module }}
        run: |
          terraform plan \
            -destroy \
            -input=false \
            -lock-timeout=5m \
            -out=destroy.tfplan \
            -var-file=../../environment/${{ github.event.inputs.environment }}/${{ github.event.inputs.module }}.tfvars
          terraform show -no-color destroy.tfplan >> "$GITHUB_STEP_SUMMARY"

      - name: Upload destroy plan
        uses: actions/upload-artifact@ea165f8d65b6e75b540449e92b4886f43607fa02 # v4
        with:
          name: terraform-destroy-plan
          path: modules/${{ github.event.inputs.module }}/destroy.tfplan
          if-no-files-found: error
          retention-days: 1

  apply-destroy:
    name: Apply reviewed destroy plan
    needs: plan-destroy
    runs-on: ubuntu-latest
    environment:
      name: ${{ github.event.inputs.environment }}
    steps:
      - name: Checkout code
        uses: actions/checkout@11d5960a326750d5838078e36cf38b85af677262 # v4
        with:
          persist-credentials: false

      - name: Set up Terraform
        uses: hashicorp/setup-terraform@b9cd54a3c349d3f38e8881555d616ced269862dd # v3
        with:
          terraform_version: 1.9.8

      - name: Authenticate to GCP
        uses: google-github-actions/auth@c200f3691d83b41bf9bbd8638997a462592937ed # v2
        with:
          workload_identity_provider: ${{ vars.WIF_PROVIDER }}
          service_account: ${{ vars.TF_SA }}

      - name: Terraform Init
        working-directory: modules/${{ github.event.inputs.module }}
        run: terraform init -backend-config=../../environment/${{ github.event.inputs.environment }}/${{ github.event.inputs.module }}.hcl

      - name: Download destroy plan
        uses: actions/download-artifact@d3f86a106a0bac45b974a628896c90dbdf5c8093 # v4
        with:
          name: terraform-destroy-plan
          path: modules/${{ github.event.inputs.module }}

      - name: Apply reviewed destroy plan
        working-directory: modules/${{ github.event.inputs.module }}
        run: terraform apply -input=false destroy.tfplan
```

## Complete CODEOWNERS entry

File: `.github/CODEOWNERS`

```text
/.github/workflows/ @neha-khobragade
```

## GitHub repository protections

### Environments

The repository has these environments:

| Environment | Status |
| --- | --- |
| `dev` | Existed already; no required reviewer |
| `qa` | Created; no required reviewer |
| `test` | Created; no required reviewer |
| `prod` | Requires `@neha-khobragade`; self-review prevented; admin bypass disabled; deployments restricted to `master` |

The `apply-destroy` job declares the selected environment. Once the workflow
change is merged, GitHub pauses that job after the plan is created. The reviewer
should inspect the plan in the run summary before approving the deployment.

### Default branch protection

`master` is configured to:

- Require a pull request and at least one approval.
- Require code-owner review for owned files.
- Dismiss stale approvals after new commits.
- Require conversations to be resolved.
- Apply rules to administrators.
- Disallow force pushes and branch deletion.

No required status-check names were configured. PR #20's existing `Terraform`
check passed.

## Required GCP setup before running

1. Create or designate a **read-only** GCP service account for Terraform plan
   operations. It must be able to read the Terraform state and inspect the
   resources needed by the plan, but must not have permission to mutate or
   destroy resources.
2. In **Settings → Secrets and variables → Actions → Variables**, add
   `TF_PLAN_SA` with that service account's email. Do not set it to the
   destroy-capable `TF_SA`.
3. Configure Google Workload Identity Federation to allow this repository's
   trusted GitHub workflow/ref to impersonate the plan service account. Grant
   only the permissions needed for planning and state access.
4. Keep `TF_SA` for the approval-gated apply job and ensure it has only the
   necessary destroy permissions. The apply job does not start until the
   selected GitHub Environment approves it.

The `TF_PLAN_SA` variable and its GCP identity were not created because no
read-only service-account identity or GCP IAM authorization was available.
Until configured, the workflow intentionally fails with a clear error before
starting Terraform.

## How to run after PR #20 is merged

1. In **Actions**, select **Terraform Destroy (manual)** and run it from
   `master`.
2. Choose the environment and `cloud_storage`; enter exactly `destroy`.
3. Inspect the destroy plan in the workflow run summary.
4. For `prod`, `@neha-khobragade` reviews the plan and approves under
   **Review deployments**. If the plan is incorrect, reject the deployment.
5. The apply job downloads and applies the same saved plan. Terraform will
   reject a stale plan if the state changed after planning.

Destroying resources is irreversible without backups or recreation. The plan
artifact is retained for one day and may be visible to repository readers, so
keep repository access appropriately restricted.

## PR and validation record

- PR: [#20 — Harden Terraform destroy workflow](https://github.com/sadaf-jamal-au27/new-git-practice/pull/20)
- Head branch: `feature/harden-destroy-workflow`
- Requested reviewer: `@neha-khobragade`
- PR check: `Terraform` passed
- Local validation: YAML parsing and `git diff --check` passed
- `actionlint`: unavailable in the local environment
