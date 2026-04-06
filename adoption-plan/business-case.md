# Business Case for IaC Adoption — Day 19

## The Framing

Leadership does not care about Terraform. They care about incidents, costs, and delivery speed. The business case must translate every technical benefit into one of those three categories.

## Business Case Table

| Business Problem | IaC Solution | Measurable Outcome |
|---|---|---|
| Infrastructure incidents from manual console errors | Code review catches mistakes before apply — no change reaches AWS without a plan review | Target: reduce infrastructure-related incidents by 50% in 90 days |
| Hours spent rebuilding environments that should be identical | Reusable modules provision a complete environment in under 10 minutes | Estimated saving: 4–8 hours per new environment setup |
| No audit trail — "who changed the security group on Friday?" | Every change is a Git commit with author, timestamp, and PR description | Full audit trail available for compliance and post-incident review |
| Developer environment differs from production, causing "works on my machine" issues | Identical Terraform configs for all environments — same module, different variable values | Eliminates environment-specific bugs before they reach production |
| New engineers take weeks to understand the infrastructure | Documented, version-controlled configurations are self-describing | New engineer time-to-first-infrastructure-change reduced from 3 weeks to 3 days |
| Credentials shared via Slack or stored in spreadsheets | Secrets managed in AWS Secrets Manager, fetched at runtime | Zero hardcoded credentials in any repository |
| No way to know what infrastructure currently costs by team or project | Consistent tagging enforced in Terraform code | Cost allocation reports accurate within one billing cycle |

## The Number That Matters Most

A single production incident caused by a manual infrastructure change costs more in engineer time — diagnosing, fixing, communicating, and writing up a post-mortem — than the entire Phase 1 and Phase 2 adoption effort. If the team has experienced even one such incident in the past six months, the business case for IaC adoption pays for itself.

Estimate conservatively: one incident at 4 hours of senior engineer time at a mid-market rate equals the value of at least two weeks of adoption work. Frame the adoption as incident insurance, not as a tooling upgrade.
