# GCP Terraform infrastructure and development

This repository contains reusable Terraform modules in `modules/`, deployable
root configurations in `stacks/`, and per-environment configuration in
`environment/`.

Each environment contains two files per service:

- `<service>.hcl` configures that environment's GCS remote-state bucket and a
  unique service state prefix.
- `<service>.tfvars` contains that environment's resource inputs. Replace the
  `REPLACE_WITH_..._PROJECT_ID` placeholders before use.

The state buckets have been created in `asia-south1`:

| Environment | GCS bucket |
| --- | --- |
| dev | `beyondthecloud-516809-tfstate-dev` |
| qa | `beyondthecloud-516809-tfstate-qa` |
| test | `beyondthecloud-516809-tfstate-test` |
| prod | `beyondthecloud-516809-tfstate-prod` |

They use uniform bucket-level access, public access prevention, object
versioning, and the CMEK key
`projects/beyondthecloud-516809/locations/asia-south1/keyRings/terraform-state/cryptoKeys/terraform-state-key`.

Each deployable root in `stacks/` declares the GCS backend in `backend.tf`.
Terraform backend configuration is only valid in a root module, so the reusable
resource modules under `modules/` intentionally do not declare a backend.

The starter modules cover APIs, VPC, Compute Engine, Cloud SQL, Cloud Storage,
and IAM. Cloud SQL uses private IP and expects the VPC module's private service
access connection to be in place.

## Local commands

For example, to plan the dev VPC:

```sh
terraform -chdir=stacks/vpc init \
  -backend-config=../../environment/dev/vpc.hcl
terraform -chdir=stacks/vpc plan \
  -var-file=../../environment/dev/vpc.tfvars
```

Apply manually only after reviewing the plan. Enable APIs first, then create the
VPC before Cloud SQL or Compute Engine. IAM and Cloud Storage can be managed
independently. Each service/environment pair has an isolated Terraform state.

## GitHub Actions

Pull requests run formatting and Terraform validation without cloud credentials.
Pushes to `develop` plan `dev`; pushes to `master` plan `prod`. Use **Run
workflow** to plan `qa`, `test`, or a specific environment. The workflow never
runs `terraform apply`.

Configure GitHub Environments named `dev`, `qa`, `test`, and `prod`. Add these
environment secrets to each one:

- `GCP_WIF_PROVIDER`: full Workload Identity Provider resource name.
- `GCP_TERRAFORM_SERVICE_ACCOUNT`: service account email allowed by that
  provider.

Use Workload Identity Federation (not a downloaded service-account key), and
grant the workflow identity only the permissions needed to read the selected
state and plan that environment. Keep backend state buckets and their contents
private.
