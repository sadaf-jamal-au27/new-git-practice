# APIs module

Enables a set of Google Cloud APIs in a project.

Example:

```hcl
module "apis" {
  source     = "./modules/apis"
  project_id = "my-project"
  services   = ["compute.googleapis.com", "storage.googleapis.com"]
}
```
