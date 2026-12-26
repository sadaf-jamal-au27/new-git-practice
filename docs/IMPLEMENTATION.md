# Pipeline implementation

## Authentication and state

Pull requests only run formatting and provider-free validation. They never
receive GCP credentials or create state. Pushes and approved manual runs use
GitHub OIDC to request short-lived credentials from GCP Workload Identity
Federation (WIF). No service-account JSON key is stored in this repository.

The Google Terraform provider reads the WIF credentials from the runner
environment. It does not declare credentials. The provider is configured with
the `project_id` input for each module.

Each module has a partial GCS backend and each environment/module pair has a
unique bucket/prefix configuration under `environment/<environment>/*.hcl`.
The deployment job passes the matching `.hcl` and `.tfvars` files.

## Branch and environment mapping

| Event | Environment | Apply |
|---|---|---|
| Pull request targeting `develop` | `dev` | No |
| Push to `develop` | `dev` | Yes |
| Pull request targeting `master` | `prod` plan context | No |
| Push to `master` | `prod` | Only after protected branch/environment approval |
| Push to `release` | `qa` | Yes |
| Manual dispatch | Explicit selection | Only when `apply=true` |

The production GitHub Environment must be configured with required reviewers.
The workflow also relies on branch protection to prevent direct or unreviewed
changes to `master`.

## Deployment order

The deployment job processes modules in this order:

1. APIs
2. VPC
3. IAM
4. Cloud Storage
5. Compute Engine
6. Cloud SQL

Terraform creates a binary plan for every module, then applies that plan in the
same runner job. A plan and apply never use different environment values or
backend paths.

## Proposed IAM

Human/developer accounts should receive only approved read roles such as
`roles/viewer` or narrower resource-viewer roles. They must not receive
`roles/owner`, `roles/editor`, resource mutation roles, or
`roles/iam.serviceAccountTokenCreator` for the Terraform service account.

The pipeline service account should receive only roles required by the
approved module resources and GCS state access, including project service
usage, VPC/network, Compute, SQL, Storage, and IAM capabilities where
explicitly approved. API enablement and IAM module changes require careful,
separate review because those permissions are sensitive.

The state bucket should grant the pipeline identity read/write object access
and permit bucket object locking. Storage data-plane mutation by humans should
be denied. Keep a separately managed break-glass administrator role and do not
grant it to normal developers.

WIF should restrict federation by repository and should additionally restrict
the subject or branch/environment claim to `master`, `develop`, `release`, and
approved manual deployments. Apply this as GCP IAM configuration only after
instructor approval.

## Troubleshooting

| Error | Likely cause | Safe fix |
|---|---|---|
| `No configuration files` | Wrong Terraform working directory | Run from `modules/<module>` |
| `could not find default credentials` | WIF auth step ran too early or trust is wrong | Verify OIDC permissions and WIF provider/SA variables |
| `Unrecognized named-value: 'var'` | Terraform syntax used in workflow YAML | Use `${{ vars.NAME }}` in workflow expressions |
| `No matching version found` | Invalid action/provider version | Pin an available Terraform/provider action version |
| OIDC token permission error | Missing job permission | Keep `id-token: write` in the workflow |
| `Missing required provider` | Module initialized or validated inconsistently | Run init and validate in the same module directory |
| Backend config file not found | Incorrect relative path | Use `../../environment/<env>/<module>.hcl` from module directory |
| Too many command-line arguments | Whitespace or shell splitting around a flag | Pass `-var-file` and each path as separate arguments |
| Permission denied | WIF is valid but the pipeline SA lacks an action | Grant only the specific approved role/permission |
| Unexpected resources proposed | Wrong environment or state prefix | Confirm `.hcl`, `.tfvars`, branch, and backend before apply |

## Cost and cleanup

No cloud resources were destroyed or provisioned by this code change.
Deployment is billable and must be approved separately. Before cleanup,
identify all module resources and state, disable deletion protection where
required, run a reviewed destroy plan, and remove only the instructor-approved
resources.
