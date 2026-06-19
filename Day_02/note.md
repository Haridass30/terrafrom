# Day 02 — Terraform Notes (main.tf)

These notes explain each block in `main.tf`, which provisions an **AWS S3 bucket**.

---

## 1. Terraform Block — Required Providers

```hcl
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}
```

- Declares **which providers** the configuration needs and where to download them.
- `source = "hashicorp/aws"` → pulls the official AWS provider from the Terraform Registry.
- `version = "~> 6.0"` → the **pessimistic version constraint**. It allows any `6.x` release (e.g. `6.1`, `6.9`) but **not** `7.0`. This keeps things stable while still getting minor updates and patches.
- Running `terraform init` reads this block, downloads the provider, and locks the exact version in `.terraform.lock.hcl`.

---

## 2. Provider Block — AWS Region

```hcl
provider "aws" {
  region = "ap-south-1"
}
```

- Configures **how** to connect to AWS.
- `region = "ap-south-1"` → all resources are created in the **Mumbai** region.
- Credentials are **not** hardcoded here — Terraform picks them up from the environment (e.g. `~/.aws/credentials`, `aws configure`, or `AWS_ACCESS_KEY_ID` / `AWS_SECRET_ACCESS_KEY` env vars).

---

## 3. Resource Block — S3 Bucket

```hcl
resource "aws_s3_bucket" "test-buck" {
  bucket = "kaaikani-tera-test-bucket-20260619"
  tags = {
    Name        = "My bucket 290"
    Environment = "Dev"
  }
}
```

- `resource "aws_s3_bucket" "test-buck"` →
  - `aws_s3_bucket` is the **resource type**.
  - `test-buck` is the **local name** used to reference this resource inside Terraform (e.g. `aws_s3_bucket.test-buck.id`).
- `bucket` → the **actual S3 bucket name**. S3 bucket names must be **globally unique** across all AWS accounts, which is why a date suffix (`20260619`) is added.
- `tags` → key/value labels for organization, cost tracking, and filtering. Tags do not affect behavior, only metadata.

---

## Workflow Commands

| Command | What it does |
|---|---|
| `terraform init` | Downloads providers and prepares the working directory. |
| `terraform plan` | Shows what Terraform **will** create/change/destroy (dry run). |
| `terraform apply` | Actually creates the resources (asks for confirmation). |
| `terraform destroy` | Tears down all resources defined in the config. |

---

## Key Takeaways

- **`required_providers`** pins the provider source and version → reproducible builds.
- **`provider`** sets connection details (region, credentials source).
- **`resource`** declares the actual infrastructure to create.
- S3 bucket names are **globally unique** — use a unique suffix.
- State is tracked in `terraform.tfstate` (already present in this folder) — never edit it by hand.
