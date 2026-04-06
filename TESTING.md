# Terramate + Terragrunt: Testing Guide

Repo: https://github.com/aarozhkov/plain-terramate

## What this repo demonstrates

Module change detection with Terramate wrapping an existing Terragrunt monorepo.

**Repo structure:**
```
terraform-modules/           # Shared modules (changed by devs)
├── my-service/              # GCP service (uses gcp-password + mymodule)
├── gcp-bucket-object/       # GCP bucket
├── aws-bucket-object/       # AWS bucket
├── dummy-output/            # Aggregator (depends on all above via terragrunt)
├── gcp-password/            # Submodule used by my-service
└── mymodule/                # Submodule used by my-service

terragrunt/                  # Root configs (owned by SRE, rarely change)
├── terragrunt.hcl           # Root config (GCS backend)
├── dev/                     # Dev environment
│   ├── env_vars.yaml
│   ├── apps/
│   │   ├── my-service/      # Sources terraform-modules/my-service
│   │   └── dummy-output/    # Sources terraform-modules/dummy-output
│   └── infra/
│       ├── aws-bucket-object/
│       └── gcp-bucket-object/
└── staging/                 # Staging environment (same structure)
```

**Dependency graph:**
```
dummy-output ──depends-on──► my-service
             ──depends-on──► aws-bucket-object
             ──depends-on──► gcp-bucket-object

my-service ──module-source──► gcp-password
           ──module-source──► mymodule
```

## Prerequisites

```bash
brew install terramate    # v0.16.0+
brew install terragrunt   # for local testing
```

## Test 1: Direct module change detection

Simulate a dev changing the `my-service` module. Terramate should detect that
`dev/apps/my-service` and `staging/apps/my-service` are affected.

```bash
# Create a feature branch (simulates a PR)
git checkout -b test/change-my-service

# Make a change to the module
echo "# dev added a feature" >> terraform-modules/my-service/main.tf

# Commit it
git add -A && git commit -m "feat: update my-service module"

# Ask Terramate: which stacks are affected?
terramate list --changed -B origin/main

# Expected output:
#   terragrunt/dev/apps/my-service
#   terragrunt/staging/apps/my-service
```

Use `--why` to see the full reasoning:
```bash
terramate list --changed -B origin/main --why

# Expected:
#   terragrunt/dev/apps/my-service - stack changed because module
#     "terraform-modules/my-service" has unmerged changes
#   terragrunt/staging/apps/my-service - same
```

Clean up:
```bash
git checkout main && git branch -D test/change-my-service
```

## Test 2: Only gcp-bucket-object module

```bash
git checkout -b test/change-gcp-bucket

echo "# fix bucket config" >> terraform-modules/gcp-bucket-object/main.tf
git add -A && git commit -m "fix: gcp bucket config"

terramate list --changed -B origin/main

# Expected output (only gcp-bucket stacks, nothing else):
#   terragrunt/dev/infra/gcp-bucket-object
#   terragrunt/staging/infra/gcp-bucket-object

git checkout main && git branch -D test/change-gcp-bucket
```

## Test 3: Transitive submodule change

`mymodule` is used inside `my-service/main.tf` via `module "mymodule" { source = "..." }`.
Terramate should trace the chain: mymodule → my-service module → my-service stacks.

```bash
git checkout -b test/change-submodule

echo "# changed submodule" >> terraform-modules/mymodule/main.tf
git add -A && git commit -m "feat: update mymodule"

terramate list --changed -B origin/main --why

# Expected output:
#   terragrunt/dev/apps/my-service - stack changed because module
#     "terraform-modules/my-service" changed because module
#     "terraform-modules/mymodule" has unmerged changes
#   terragrunt/staging/apps/my-service - same

git checkout main && git branch -D test/change-submodule
```

## Test 4: Root config change (SRE changes env_vars)

```bash
git checkout -b test/change-env-vars

echo "new_var: true" >> terragrunt/dev/env_vars.yaml
git add -A && git commit -m "feat: add new var to dev"

terramate list --changed -B origin/main

# Expected: all dev stacks (since all of them read env_vars.yaml via
# find_in_parent_folders), but NOT staging stacks

git checkout main && git branch -D test/change-env-vars
```

## Test 5: Run terragrunt plan on changed stacks only

This is the actual CI workflow — plan only what changed:

```bash
git checkout -b test/plan-demo

echo "# feature change" >> terraform-modules/gcp-bucket-object/main.tf
git add -A && git commit -m "feat: update gcp bucket"

# Run terragrunt plan for each changed stack
terramate run \
  --changed \
  -B origin/main \
  -- \
  terragrunt plan -no-color

# This runs `terragrunt plan` ONLY in:
#   terragrunt/dev/infra/gcp-bucket-object/
#   terragrunt/staging/infra/gcp-bucket-object/
# and skips all other stacks

git checkout main && git branch -D test/plan-demo
```

## Test 6: Execution order (dependency-aware)

Terramate parsed Terragrunt `dependency` blocks and knows that
`dummy-output` must run after `my-service`, `aws-bucket-object`, `gcp-bucket-object`.

```bash
# Show execution order
terramate list --run-order

# Expected: infra stacks and my-service first, dummy-output last
```

## Key Terramate commands

```bash
# List all stacks
terramate list

# List changed stacks (compare to origin/main)
terramate list --changed -B origin/main

# List changed stacks with reasoning
terramate list --changed -B origin/main --why

# Show execution order
terramate list --run-order

# Run a command on changed stacks only
terramate run --changed -B origin/main -- terragrunt plan

# Run a command on ALL stacks (respecting order)
terramate run -- terragrunt plan

# Show stack metadata (dependencies, tags, etc.)
terramate debug show metadata
```

## How change detection works

1. **Terramate parses Terragrunt** — reads `terraform { source }` to know which
   module each stack uses
2. **Follows module references** — if module A uses `module "B" { source = "..." }`,
   Terramate knows A depends on B
3. **Git diff** — compares current branch to base (e.g., `origin/main`)
4. **Maps changed files to stacks** — if `terraform-modules/X/` changed, any stack
   that sources X (directly or transitively) is marked as changed

**No atlantis.yaml needed.** No `when_modified` paths to maintain. Terramate
discovers everything from the Terragrunt and Terraform HCL.

## What this means for our infra/deployment repo

With 67 shared modules and 278 terragrunt units:
- Terramate would auto-discover all stacks via `terramate create --all-terragrunt`
- Module change detection works out of the box (parses `terraform.source`)
- Transitive dependencies are followed (module-in-module)
- Execution ordering comes from Terragrunt `dependency` blocks
- No atlantis.yaml maintenance — Terramate IS the change detection layer
