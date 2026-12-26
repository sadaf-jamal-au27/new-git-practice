# Student Assignment: Pipeline-Only Terraform on GCP

## Scenario

You are a platform engineering team. Your team manages Google Cloud
infrastructure as code, but changes must not be applied from developer laptops.
All cloud authentication and Terraform deployment must happen through GitHub
Actions using keyless Workload Identity Federation.

The starter repository contains Terraform modules, environment-specific
variables and backend configuration, and an initial workflow. The workflow is
intentionally incomplete: inspect it carefully and do not assume that a green
workflow means the correct environment or resources were used.

## Learning outcomes

By completing this assignment, you will be able to:

1. Explain the purpose of Terraform configuration, variables, outputs, and state.
2. Separate environment inputs (`.tfvars`) from backend state settings (`.hcl`).
3. Configure and explain a GCS remote backend with isolated state prefixes.
4. Authenticate GitHub Actions to GCP with WIF and no long-lived JSON key.
5. Design a branch-to-environment deployment workflow.
6. Use pull-request review, protected branches, and production approvals.
7. Enforce pipeline-only infrastructure changes through IAM.
8. Diagnose Terraform and GitHub Actions errors from logs.

## Required safety rules

- Do not run `terraform init`, `terraform plan`, or `terraform apply` locally
  against a real GCP project.
- Do not create or download a service-account JSON key.
- Do not commit credentials, state, plan files, or secret values.
- Do not deploy to production or use real billable resources without instructor
  approval.
- Perform cloud deployment only in the instructor-approved project and
  environment.
- If the instructor has not provided a safe sandbox and WIF identity, complete
  the workflow using validation and mocked/review-only steps; do not improvise
  cloud access.

## Starting repository

Review these paths before changing anything:

- `.github/workflows/ci.yaml`
- `modules/*/*.tf`
- `environment/{dev,qa,test,prod}/*`
- `.gitignore`
- `README.md`

Write down:

1. Which modules exist?
2. Which module outputs are consumed by other modules, if any?
3. What differs between an environment `.tfvars` file and `.hcl` file?
4. Which state bucket and prefix does each environment/module use?
5. Which workflow steps authenticate to GCP and invoke Terraform?
6. Which branch and environment does the current workflow actually select?

## Work items

### 1. Audit and explain the starter

Inspect the current workflow and list at least five risks or missing pieces.
Consider:

- Does the workflow deploy every module or only one?
- Does each environment use its own backend and variables?
- Is `terraform apply` limited to a successful push/merge event?
- Can a pull request apply changes?
- Does the workflow save and apply the reviewed plan?
- Are action versions and GitHub variable names consistent?
- Are any project IDs still placeholders?
- Does Terraform format and validate every module?

Include a short explanation of each issue and its impact in your submission.

### 2. Add provider configuration where needed

Review each module's provider requirements and resource arguments. Add a
`providers.tf` file only if it is needed to configure project, region, or other
provider settings. Keep credentials out of Terraform configuration; WIF should
provide credentials to the Google provider through the runtime environment.

Explain why the Google provider can use WIF credentials without a JSON key.

### 3. Complete workflow validation

Update GitHub Actions so pull requests run:

```text
terraform fmt -check
terraform init -backend=false
terraform validate
```

Validation should cover every module. It must not authenticate to GCP or run
`terraform apply` for an untrusted pull request.

### 4. Configure WIF for the pipeline

Using instructor-provided GCP and GitHub details:

1. Create/configure a **Workload Identity Pool** (workload, not workforce).
2. Add an OIDC provider for GitHub Actions.
3. Map the GitHub subject, repository, and repository owner attributes.
4. Restrict the provider condition to the approved repository and, where
   appropriate, allowed branches or deployment environments.
5. Allow the approved GitHub identity to impersonate the dedicated Terraform
   service account.
6. Configure GitHub Actions variables with the provider resource name and
   service-account email.
7. Verify the workflow uses `permissions: id-token: write`.

Do not include provider identifiers, account addresses, or project identifiers
in public course materials if they are specific to your organization's setup.
Use placeholders in screenshots and documentation.

### 5. Implement environment and branch promotion

Implement and document this promotion model:

| Branch/event | Environment | Expected behavior |
|---|---|---|
| Pull request to `develop` | `dev` | Format, validate, and plan; no apply |
| Push/merge to `develop` | `dev` | Plan, then apply according to team policy |
| Pull request to `master` from `feature-release/*` | `prod` plan context | Review/plan only; no apply |
| Push/merge to `master` | `prod` | Apply only after protected-branch and production-environment approval |
| Push/merge to `release` | `qa` | Plan and apply according to team policy |
| Manual run | selected `dev`, `qa`, or `test` | Require an explicit selection; apply only if explicitly approved |

Feature branches should merge into their target integration branch through a
pull request. Do not deploy production merely because a branch name starts
with `feature-release/`; production apply must happen after merge to protected
`master` and required environment approval.

Use a saved Terraform plan for the apply step so the applied changes are the
reviewed changes. Ensure plan and apply use the same environment, module, and
backend state. Do not pass an unreviewed plan between unrelated runs.

> The existing starter may not implement this table. Identify mismatches and
> correct them as part of the assignment.

### 6. Deploy modules safely

In the instructor-approved sandbox only:

1. Enable required APIs.
2. Deploy the VPC before Compute Engine or Cloud SQL.
3. Deploy independent modules only after checking their dependencies.
4. Use the environment-specific backend configuration and variable file.
5. Review the plan before any apply.
6. Capture evidence showing which environment and modules ran.

If real deployment is not approved, submit a successful format/validation run
and a plan-only or simulated deployment instead.

### 7. Enforce pipeline-only changes with IAM

Write an IAM design that:

- Gives student/developer human accounts the read permissions they need.
- Does not grant human users project Owner/Editor or resource mutation roles.
- Does not let human users impersonate the Terraform service account.
- Gives the pipeline service account only the permissions required by the
  modules, state bucket, and API enablement.
- Uses a separate break-glass administrator for emergency recovery.
- Protects the GitHub `master` branch and production Environment.

Do not remove your own administrative access or change organization/project IAM
without instructor approval. For this assignment, submit the proposed IAM
bindings for review before applying them.

### 8. Troubleshoot and explain

For each error below, explain the likely cause and a safe fix:

| Error | Possible cause to investigate |
|---|---|
| `No configuration files` | Terraform ran in the wrong directory |
| `could not find default credentials` | WIF authentication step/permissions are missing or misconfigured |
| `Unrecognized named-value: 'var'` in workflow YAML | GitHub Actions variable syntax should use `vars.NAME`, not Terraform `var.NAME` |
| `No matching version found` | Action or provider version may be invalid or unavailable |
| OIDC token permission error | Workflow may be missing `id-token: write` |
| `Missing required provider` | `init` and `validate` may be using different module directories |
| Backend config file not found | Relative path may not match the Terraform working directory |
| Too many command-line arguments | A space may have been added after `-var-file=` or another flag |
| Permission denied | WIF may work, but the pipeline service account may lack a required permission |
| Unexpected resources proposed | Wrong `.tfvars`, backend bucket, or prefix may have been selected |

Always inspect the first failing step and Terraform's selected project, backend,
and plan before retrying.

## Deliverables

Submit a pull request containing:

1. Updated GitHub Actions workflow.
2. Any required Terraform provider configuration.
3. A short architecture note showing workflow, WIF, service account, Terraform,
   and GCS state relationships.
4. A branch/environment mapping and IAM proposal.
5. A troubleshooting table with at least five diagnosed errors.
6. Screenshots or links to workflow runs for PR validation and the approved
   deployment path (mask organization-specific identifiers).
7. A cost and cleanup note describing what was created and who approved cleanup.

Do not submit JSON keys, credentials, Terraform state, or unredacted secrets.

## Acceptance criteria

| Area | Complete when |
|---|---|
| Terraform structure | All modules format and validate successfully |
| Environment config | Each run selects the correct environment `.hcl` and `.tfvars` |
| Remote state | State is remote, private, persistent, and isolated by environment/module |
| WIF | Pipeline authenticates without a JSON key and trust is repository-restricted |
| Pull requests | PR checks run without applying infrastructure |
| Branch flow | Feature work promotes through PRs; production apply follows merge to protected `master` |
| Plan/apply | The applied saved plan is the one generated for that run/environment |
| IAM | Humans cannot mutate infrastructure or impersonate the pipeline identity |
| Protection | Production requires the configured review/approval gate |
| Documentation | Setup, workflow, troubleshooting, and cleanup are explained |

## Suggested grading rubric (100 points)

| Category | Points |
|---|---:|
| Terraform files, formatting, and validation | 15 |
| State backend understanding and environment isolation | 15 |
| WIF setup and keyless authentication | 20 |
| Correct branch/environment and PR/apply behavior | 20 |
| IAM least privilege and pipeline-only enforcement | 15 |
| Troubleshooting evidence and technical explanation | 10 |
| Documentation quality and safe cleanup | 5 |

## Reflection questions

1. Why does changing a local Terraform command to a GitHub Actions command not
   by itself enforce pipeline-only deployments?
2. Why should each environment/module use a distinct state prefix?
3. What problem does WIF solve compared with a service-account JSON key?
4. Why should a pull request plan but not apply?
5. Why must a saved plan and its apply use the same environment and state?
6. What is the difference between GitHub Actions variables and Terraform input
   variables?
7. Which permission should be removed from a human account to prevent local
   Terraform changes, and what separate permission should also be checked?
8. How would you recover safely if Terraform state became inconsistent?
