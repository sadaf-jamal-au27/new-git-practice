# Terraform + GitHub Actions + GCP: Project Guide

## Project goal

Build and operate Google Cloud infrastructure using Terraform, with all
infrastructure changes executed by GitHub Actions. Engineers submit code through
Git; they do not run Terraform `init`, `plan`, or `apply` from their laptops.
GitHub Actions authenticates to Google Cloud using Workload Identity Federation
(WIF), not a downloaded service-account JSON key.

> **Safety note:** This repository is a learning starter, not a production-ready
> deployment workflow. Review and complete the assignment in
> [STUDENT_ASSIGNMENT.md](./STUDENT_ASSIGNMENT.md) before enabling cloud changes.

## Repository map

```text
new-git-practice/
├── .github/workflows/ci.yaml
├── docs/
│   ├── PROJECT_GUIDE.md
│   └── STUDENT_ASSIGNMENT.md
├── environment/
│   ├── dev/
│   ├── qa/
│   ├── test/
│   └── prod/
└── modules/
    ├── apis/
    ├── iam/
    ├── vpc/
    ├── cloud_storage/
    ├── cloud_sql/
    └── compute_engine/
```

Each module currently has Terraform files that form a deployable root
configuration, including its own partial GCS backend declaration. In a larger
Terraform design, reusable child modules and deployable root configurations are
usually separated. This lab keeps the layout small so students can focus on the
pipeline and state concepts.

## Terraform file types

| File | Purpose |
|---|---|
| `.tf` | Terraform configuration: resources, provider requirements, variables, and outputs |
| `.tfvars` | Input values for a particular environment, passed with `-var-file` |
| `.hcl` | Backend configuration such as GCS bucket and state prefix, passed to `terraform init` |

HCL means **HashiCorp Configuration Language**.

The backend configuration is separate from ordinary input variables. Terraform
uses the backend configuration during initialization, before it evaluates
resource variables.

## Modules and dependencies

The modules in this project manage:

- `apis`: enables Google APIs needed by resources.
- `iam`: creates a runtime service account and grants its configured project roles.
- `vpc`: creates a custom network, subnet, and private service networking connection.
- `cloud_storage`: creates a private Cloud Storage bucket.
- `compute_engine`: creates a VM in an existing network and subnet.
- `cloud_sql`: creates a private-IP Cloud SQL instance and database.

Recommended order for a first deployment:

1. APIs
2. VPC
3. IAM and Cloud Storage
4. Compute Engine and Cloud SQL

Compute Engine and Cloud SQL require the network resources to exist first.
Cloud SQL also depends on the VPC private-services connection.

## Remote state

Terraform state records the resources managed by a Terraform configuration.
The workflow stores state in a private Google Cloud Storage bucket.

Each environment uses a state bucket, and each module uses a unique prefix:

```hcl
bucket = "YOUR_ENVIRONMENT_STATE_BUCKET"
prefix = "terraform/ENVIRONMENT/MODULE"
```

For example, the `dev` APIs state should have its own prefix, separate from the
`dev` VPC state. Keep state buckets private and grant access only to the
pipeline identity and approved administrators.

Important concepts:

- Create the state bucket before running Terraform against it.
- Terraform creates the state object after its first successful state write.
- A unique prefix isolates state between modules and environments.
- Bucket object versioning helps recover previous state versions.
- The hosted GitHub runner is temporary; the remote state persists between runs.
- Never commit Terraform state files, plans, credentials, or service-account keys.

## Keyless authentication with WIF

The GitHub Actions job requests a short-lived OIDC token. Google Cloud checks
the Workload Identity Pool and Provider conditions, then allows an approved
repository workflow to impersonate a dedicated Terraform service account.

```text
GitHub Actions OIDC token
        ↓
Workload Identity Pool and Provider checks
        ↓
Repository and branch/repository-owner conditions
        ↓
Terraform service account short-lived credentials
        ↓
Terraform accesses GCP APIs and remote state
```

The provider resource name and service-account email are configuration values,
not JSON credentials. Store them as GitHub Actions variables, for example:

```text
WIF_PROVIDER = projects/PROJECT_NUMBER/locations/global/workloadIdentityPools/POOL/providers/PROVIDER
TF_SA        = TERRAFORM_SERVICE_ACCOUNT@PROJECT_ID.iam.gserviceaccount.com
```

The exact variable names must match the workflow's `${{ vars.NAME }}` references.
WIF setup should restrict access to the intended GitHub repository (and, where
practical, expected branches/environments). Do not download or commit a service
account key.

## IAM: pipeline-only infrastructure changes

IAM controls what can be changed in GCP. It does not distinguish whether a
Terraform command came from a laptop or a GitHub runner when both identities
have the same permissions.

For this project:

- Student/developer human accounts should have only the read permissions needed
  for their work and should not be able to impersonate the Terraform service
  account.
- The Terraform service account used by GitHub Actions receives the required
  infrastructure permissions, scoped to the target project and resources.
- Avoid broad roles such as Owner or Editor for routine use.
- Protect service-account impersonation permissions and review IAM changes.
- Use a separate break-glass administrator for recovery, not a daily student
  account.

An administrator should confirm the exact least-privilege role set before
deployment. The needed permissions depend on which APIs and resources the
modules manage, the state bucket, and whether the pipeline changes IAM bindings.

## Branch and environment promotion

The intended learning flow is:

```text
feature/<work> → develop → dev
feature-release/<work> → master → prod
release → qa
```

The `test` environment is available for manual or instructor-directed practice.
Branch protection should require pull requests and reviews for protected
branches. Production deployment should use a protected GitHub Environment with
required approval.

Students must verify that the workflow selects the correct `.hcl` and `.tfvars`
files for the selected environment. Never let a production branch accidentally
use `dev` values or state.

## Local versus pipeline commands

Students may use local editor, Git, and non-cloud checks. The pipeline is the
only place that should run:

```text
terraform init
terraform plan
terraform apply
```

Enforce this with IAM: human accounts must not have infrastructure mutation
permissions or permission to impersonate the pipeline service account. A
workflow convention alone cannot prevent a user with sufficient GCP IAM access
from running Terraform locally.

## Glossary

| Term | Meaning |
|---|---|
| Terraform provider | Plugin that lets Terraform communicate with a platform such as GCP |
| Terraform state | Persistent record of the resources managed by a configuration |
| Backend | Location and mechanism Terraform uses to store state |
| Plan | Preview of proposed infrastructure changes |
| Apply | Executes the changes in a Terraform plan |
| OIDC | Token protocol used by GitHub Actions to prove workflow identity |
| WIF | Google Cloud federation that exchanges an external identity for short-lived Google credentials |
| Service account | GCP workload identity used by the pipeline |
| GitHub Environment | Deployment target that can hold variables/secrets and enforce approval rules |

## Troubleshooting approach

When a workflow fails:

1. Find the first failing step; later failures may only be consequences.
2. Check the step's working directory and relative paths.
3. Confirm the Terraform version and provider initialization.
4. Confirm the selected environment and matching `.hcl` / `.tfvars` files.
5. For authentication errors, inspect OIDC permissions, WIF conditions, and
   service-account impersonation binding. Never fix WIF by adding a JSON key.
6. For permission errors, identify the missing action and grant only the needed
   role to the pipeline service account.
7. For state errors, check bucket access, backend bucket name, prefix, and state
   lock behavior before retrying.
