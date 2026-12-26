# GCP Terraform infrastructure

This repository contains reusable Terraform modules in `modules/` and
per-environment configuration in `environment/`.

Student learning materials:

- [Project guide](./docs/PROJECT_GUIDE.md)
- [Student assignment](./docs/STUDENT_ASSIGNMENT.md)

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

Each module declares a partial GCS backend in `backend.tf`. The pipeline
supplies the bucket and state prefix for the selected environment at
`terraform init` time.

The starter modules cover APIs, VPC, Compute Engine, Cloud SQL, Cloud Storage,
and IAM. Cloud SQL uses private IP and expects the VPC module's private service
access connection to be in place.

## Local commands

No deployable root configuration is present yet. A root module must call the
selected modules and define a GCS backend before Terraform can create resources.
Until that is added, `.tfvars` files are configuration inputs and do not run
standalone.

When a root module is added, enable APIs first, then create the VPC before
Cloud SQL or Compute Engine. IAM and Cloud Storage can be managed
independently. Each service/environment pair should use its own backend prefix.

## GitHub Actions

GitHub Actions validates and deploys the reusable modules directly.

Branch flow:

- `feature/*` changes are promoted through `develop` and use the `dev` environment.
- `feature-release/*` changes use the `prod` environment and are merged into
  `master`.
- Pushes to `develop` use `dev`; pushes to `release` use `qa`; pushes to
  `master` use `prod`.

Pull requests run formatting and validation without GCP credentials. Pushes run
plans and apply the plans to the selected environment. Manual workflow runs can
select `dev`, `qa`, `test`, or `prod` and choose whether to apply.

Configure these GitHub repository or environment variables:

- `WIF_PROVIDER`: full Workload Identity Provider resource name
- `TF_SA`: Terraform service account email
