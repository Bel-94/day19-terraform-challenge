# Current State Assessment — Day 19

## How infrastructure is currently provisioned

Infrastructure in my current context is provisioned through a mix of manual AWS Console clicks and ad-hoc CLI commands. There is no single source of truth. Some resources were created by clicking through the console, some were created using the AWS CLI directly, and some were created by Terraform configurations from earlier in this challenge. The result is that the actual state of AWS does not match any single document or codebase.

## How many people are involved and what the approval process looks like

Currently one person — me — manages infrastructure changes for this challenge environment. There is no formal approval process. Changes are made directly without review. In a real team context at entry level, the typical pattern I have observed is that infrastructure changes go through a senior engineer, often informally via Slack or email, without a written record of what changed, why, or who approved it.

## How often infrastructure changes cause incidents

In this challenge context, approximately 30% of apply runs have produced unexpected behaviour — health check failures from wrong user data, security group configuration drift, naming conflicts during create_before_destroy operations. In a team environment without IaC, this rate would be higher because there is no plan output to review before changes apply.

## Whether drift exists between documentation and actual infrastructure

Yes. Significant drift exists. Resources created during earlier challenge days were built with configurations that have since been refactored. The console shows resources that do not match the latest Terraform code. Some resources from earlier days were never destroyed and are now orphaned — no code manages them, they just exist.

## How secrets are managed

Currently credentials are stored in environment variables and the AWS credentials file (~/.aws/credentials). No secrets are hardcoded in .tf files. However, the state file contains plaintext sensitive values and is stored in S3 with encryption enabled. In a real team context, shared credentials passed via Slack or stored in spreadsheets would be the more common problem.

## Team familiarity with version control for infrastructure

Low. Application code goes through Git and pull requests. Infrastructure changes have historically been made directly — no version control, no review, no history. This is the most significant gap between current state and production-grade IaC practice.

## Executive or management appetite for a tooling change

Neutral to positive in theory, resistant in practice. The typical response is "yes we should do this" followed by "but we cannot stop current work to do it." This is why the incremental approach matters — it must not require stopping existing work.

## What it would take to trust automated deployments

Three things: (1) a working example that runs in a real environment without breaking anything, (2) visibility into what the automation is doing — specifically a mandatory terraform plan review step before any apply runs, and (3) a rollback story — what happens when an automated deploy goes wrong and who is responsible.
