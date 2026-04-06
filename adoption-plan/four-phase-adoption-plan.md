# Four-Phase IaC Adoption Plan — Day 19

## Guiding Principle

Never migrate everything at once. Each phase must be small enough to show results within two to four weeks and must not require stopping existing work to complete. Every phase builds on the last. If a phase fails, the previous phase is still intact and working.

---

## Phase 1 — Start With Something New (Weeks 1–2)

### What gets done
Pick one piece of new infrastructure that does not exist yet and provision it entirely with Terraform. Do not touch existing infrastructure. The first success must be risk-free. A good candidate: a new S3 bucket for application logs, a new IAM role for a specific service, or a new CloudWatch log group.

The configuration must include remote state in S3 from day one. No local state files. This establishes the correct pattern from the beginning so it does not need to be retrofitted later.

### Who does it
One engineer — ideally the person most familiar with both infrastructure and Git. Everyone else observes and asks questions. The goal is one working example, not full team participation yet.

### Success criteria
- Terraform configuration exists in a Git repository
- Remote state configured in S3 with encryption and locking
- At least one other engineer has run terraform plan and understood the output
- The resource was merged via a pull request, not pushed directly to main
- terraform plan shows "No changes" after the initial apply

### Timeline
Two weeks. One week to write the config and get it reviewed, one week to apply and verify.

### What must not happen
Do not attempt to import existing resources yet. Do not try to manage everything. One resource, fully done correctly, is the only goal.

---

## Phase 2 — Import Existing Infrastructure (Weeks 3–6)

### What gets done
Now that the team has a working example and understands the workflow, begin importing critical existing resources into Terraform management using terraform import. Start with resources that change frequently or have caused incidents. Do not try to import everything.

Priority order for importing:
1. Security groups (frequently changed, often cause incidents)
2. S3 buckets (critical data stores)
3. IAM roles and policies (security-sensitive, often undocumented)
4. Load balancers and target groups (directly affect application availability)

For each resource: write the resource block first, run terraform import, then run terraform plan until it shows "No changes."

### Who does it
Two engineers working together — one writes the resource block, one verifies the plan output. Pairing reduces errors and spreads knowledge.

### Success criteria
- At least five existing resources imported into Terraform management
- Every imported resource has a passing terraform plan showing "No changes"
- No manual console changes to imported resources after import
- A runbook documenting the import process so any engineer can repeat it

### Timeline
Four weeks. One to two resources per week. Do not rush — a botched import that destroys a resource is worse than leaving it unmanaged.

---

## Phase 3 — Establish Team Practices (Weeks 7–10)

### What gets done
Now that multiple engineers are writing Terraform, establish the practices that prevent configuration drift and deployment accidents.

Required practices:
- All Terraform changes go through pull requests — no direct commits to main
- terraform plan output is pasted into the PR description for review
- Automated terraform validate and terraform fmt run in CI on every PR
- State locking enforced — no manual state file manipulation
- Module versioning established — shared modules are tagged and sourced by version
- Zero manual console changes to Terraform-managed resources

The last point is the hardest culturally. The console is fast and familiar. The discipline of never making a console change to a managed resource must be established as a team norm, not an individual preference.

### Who does it
All engineers. This phase requires team agreement, not just technical implementation.

### Success criteria
- CI/CD pipeline runs terraform validate and fmt on every PR
- All team members have submitted at least one Terraform PR
- No manual console changes in the last two weeks that were not reflected in code
- Module registry established with at least one shared, versioned module

### Timeline
Four weeks. The technical parts take one week. The cultural change takes the rest.

---

## Phase 4 — Automate Deployments (Weeks 11–12)

### What gets done
Connect Terraform to the CI/CD pipeline so that merges to main trigger terraform apply automatically. Infrastructure changes now go through exactly the same process as application code — pull request, review, merge, deploy.

This phase also includes establishing runbooks for:
- What to do when an automated apply fails
- How to handle emergency manual changes (make the change, then codify it within 24 hours)
- How to recover from state drift

### Who does it
One senior engineer sets up the pipeline. All engineers test it with low-risk changes first.

### Success criteria
- Every infrastructure change for the past two weeks has been deployed by the pipeline, not by a human running terraform apply locally
- At least one rollback has been tested and documented
- The team can answer "what changed in production infrastructure last week" by reading git log

### Timeline
Two weeks.

---

## Summary

| Phase | Duration | Goal | Risk Level |
|---|---|---|---|
| 1 — Start new | 2 weeks | First working example | Very low |
| 2 — Import existing | 4 weeks | Existing resources under management | Medium |
| 3 — Team practices | 4 weeks | Consistent process across the team | Low |
| 4 — Automate | 2 weeks | Pipeline-driven deployments | Medium |
