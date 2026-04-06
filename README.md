# Day 19 — IaC Adoption Strategy & Terraform Import

## Overview

Day 19 covers two things: a complete Infrastructure as Code adoption strategy for teams, and a hands-on `terraform import` exercise that demonstrates how to bring existing AWS resources under Terraform management without recreating them.

The adoption strategy answers the question: *how do you introduce Terraform into an organisation that already has infrastructure running?* The import exercise answers the practical follow-up: *how do you actually do it for resources that already exist?*

---

## Project Structure

```
day_19/
├── adoption-plan/
│   ├── current-state-assessment.md     # Honest audit of infrastructure before IaC
│   ├── four-phase-adoption-plan.md     # 12-week phased rollout plan
│   └── business-case.md               # Leadership-facing justification for IaC adoption
├── terraform-import-exercise/
│   ├── backend.tf                      # S3 remote state + state locking config
│   ├── main.tf                         # Resource blocks matching existing AWS resources
│   ├── variables.tf                    # Bucket name and IAM username inputs
│   └── outputs.tf                      # ARNs and summary of imported resources
├── images/                             # Screenshots from the import exercise
└── README.md
```

---

## Part 1 — IaC Adoption Strategy

### Current State Assessment

`current-state-assessment.md` documents the infrastructure reality before IaC adoption:

- Resources provisioned through a mix of console clicks, CLI commands, and earlier Terraform runs no single source of truth
- No formal approval process for infrastructure changes
- ~30% of apply runs produced unexpected behaviour during the challenge
- Significant drift between documentation and actual AWS state orphaned resources from earlier days with no code managing them
- Credentials stored in environment variables and `~/.aws/credentials` — no hardcoded secrets, but state file contains plaintext sensitive values
- Infrastructure changes have no version control history

### Four-Phase Adoption Plan

`four-phase-adoption-plan.md` outlines a 12-week rollout designed around one principle: never require stopping existing work.

| Phase | Duration | Goal | Risk |
|---|---|---|---|
| 1 — Start new | Weeks 1–2 | Provision one new resource with Terraform, remote state from day one | Very low |
| 2 — Import existing | Weeks 3–6 | Bring critical existing resources under Terraform management | Medium |
| 3 — Team practices | Weeks 7–10 | PRs, CI validation, no manual console changes to managed resources | Low |
| 4 — Automate | Weeks 11–12 | Pipeline-driven deployments, rollback runbooks | Medium |

### Business Case

`business-case.md` translates every technical benefit into the three things leadership actually cares about: incidents, costs, and delivery speed.

The core argument: a single production incident caused by a manual infrastructure change costs more in senior engineer time than the entire Phase 1 and Phase 2 adoption effort. Frame IaC adoption as incident insurance, not a tooling upgrade.

---

## Part 2 — Terraform Import Exercise

### What This Demonstrates

The import workflow is the practical implementation of Phase 2 from the adoption plan. It shows how to bring resources that already exist in AWS into Terraform state without destroying and recreating them.

The workflow for each resource:
1. Write a resource block that describes the existing resource exactly
2. Run `terraform import` to add it to the state file
3. Run `terraform plan` and iterate until the output shows **"No changes"**

### Resources Imported

Two existing AWS resources from earlier challenge days are brought under Terraform management:

**S3 State Bucket** (created Day 6)  imported as four separate resource blocks because Terraform manages S3 bucket properties as distinct resources:
- `aws_s3_bucket.state_bucket` — the bucket itself
- `aws_s3_bucket_versioning.state_bucket_versioning` — versioning configuration
- `aws_s3_bucket_server_side_encryption_configuration.state_bucket_encryption` — AES256 encryption at rest
- `aws_s3_bucket_public_access_block.state_bucket_pab` — all four public access block settings set to `true`

**IAM User** (created Day 2):
- `aws_iam_user.admin_user` — the `belinda.admin` deployment user

### Backend Configuration

State for this exercise is stored in the same S3 bucket being imported, an intentional self-referential setup that demonstrates the bucket is already functional as a remote backend.

```
bucket: belinda-terraform-state-30daychallenge
key:    day19/import-exercise/terraform.tfstate
region: us-east-1
```

State locking uses the native S3 locking introduced in Terraform 1.6 (`use_lockfile = true`) — no DynamoDB table required.

---

## Running the Import Exercise

### Prerequisites

- Terraform >= 1.6.0
- AWS CLI configured with credentials that have S3 and IAM read/write access
- The S3 bucket `belinda-terraform-state-30daychallenge` and IAM user `belinda.admin` must already exist in `us-east-1`

### Steps

```bash
cd terraform-import-exercise
terraform init
```

```bash
# Import the S3 bucket
terraform import aws_s3_bucket.state_bucket belinda-terraform-state-30daychallenge
```

![Import S3 bucket](images/import-s3-bucket.png)

```bash
# Import versioning configuration
terraform import aws_s3_bucket_versioning.state_bucket_versioning belinda-terraform-state-30daychallenge
```

![Import S3 bucket versioning](images/import-s3-bucket-versioning.png)

```bash
# Import encryption configuration
terraform import aws_s3_bucket_server_side_encryption_configuration.state_bucket_encryption belinda-terraform-state-30daychallenge
```

![Import S3 bucket encryption](images/import-s3-bucket-encryption.png)

```bash
# Import public access block
# Note: if this returns "Cannot import non-existent remote object", the config does not exist yet.
# Run: terraform apply -target=aws_s3_bucket_public_access_block.state_bucket_pab instead.
terraform import aws_s3_bucket_public_access_block.state_bucket_pab belinda-terraform-state-30daychallenge
```

```bash
# Import IAM user
terraform import aws_iam_user.admin_user belinda.admin
```

![Import IAM user](images/import-iam-user.png)

### Verify — The Critical Step

```bash
terraform plan
# Goal: "No changes. Your infrastructure matches the configuration."
```

![Terraform plan — No changes](images/terraform-plan.png)

### Confirm State Contents

```bash
terraform state list
```

![Terraform state list](images/terraform-state-list.png)

Expected output:
```
aws_iam_user.admin_user
aws_s3_bucket.state_bucket
aws_s3_bucket_public_access_block.state_bucket_pab
aws_s3_bucket_server_side_encryption_configuration.state_bucket_encryption
aws_s3_bucket_versioning.state_bucket_versioning
```

---

## Key Concepts

**Why "No changes" is the goal** — after importing, `terraform plan` showing no changes means the resource block you wrote exactly matches what exists in AWS. The config and reality are in sync. Any diff means drift exists and Terraform will attempt to correct it on the next apply.

**Import vs Apply** — `terraform import` is for resources that already exist. If a resource does not exist in AWS yet (like a missing public access block configuration), `terraform apply` is the correct path — it creates the resource and adds it to state in one step.

**Drift is normal during import** — if `terraform plan` shows changes after importing, that is not a failure. It means the actual resource configuration differs from what you wrote. Either update the resource block to match reality, or apply to make reality match the config. For security settings like versioning and encryption, applying to enforce the correct config is the right call.

**S3 bucket sub-resources** — AWS treats S3 bucket properties (versioning, encryption, public access block) as separate API resources. Terraform models them the same way — each requires its own resource block and its own import command.

---

## Let's Connect

If this walkthrough helped you understand Terraform imports or IaC adoption, I'd love to hear from you. I write about cloud engineering, DevOps, Terraform, and AWS on my blog. Follow along for more content from the 30 Days Terraform Challenge and beyond.

- [Connect with me on LinkedIn](https://www.linkedin.com/in/belinda-ntinyari/) — let's talk cloud, infrastructure, and career
- [Read my articles on Medium](https://medium.com/@ntinyaribelinda) — deep dives into Terraform, AWS, and everything I'm learning

If you found this useful, share it with someone who's trying to get their team onto IaC. It might save them a production incident.
