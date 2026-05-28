# CIVET Pipeline Skill

A Codex skill for working with **CIVET neuroimaging pipeline projects** from start to finish.

This skill is meant for real project work, not just documentation lookup. It helps Codex understand what kind of CIVET artifact a user has in front of them, route to the right workflow, and produce the next useful step with as little guesswork as possible.

## What This Skill Helps With

The skill is designed to support the most common CIVET tasks:

- preparing CIVET inputs and subject lists
- generating Docker-based `CIVET_Processing_Pipeline` commands
- auditing existing CIVET output folders
- reading logs and troubleshooting failed or incomplete runs
- summarizing QC outputs and identifying files that need human review
- preparing SurfStat / MATLAB handoff files
- separating **single-subject sanity checks** from **group-level GLM workflows**
- handling age-analysis routing for SurfStat
- planning average surface template creation for cohort studies

In short: if the user says "run CIVET", "what failed?", "make QC", "prepare SurfStat", or "help me build a surface template", this skill is meant to take over.

## How The Skill Thinks

This skill does **not** assume every project starts from raw `.mnc` inputs.

Instead, it first asks:

1. What artifact does the user already have?
2. What are they trying to do with it?

That means the skill can start from any of these:

- raw MINC files
- a CIVET `targetdir`
- a single subject output folder
- `logs/`
- `verify/`
- QC tables
- `thickness/` outputs
- a SurfStat glimfile
- a MATLAB / SurfStat script
- a surface-template request

Then it routes to the correct branch:

- **from-scratch CIVET run**
- **output audit / troubleshooting**
- **QC review**
- **SurfStat single-subject**
- **SurfStat group / GLM**
- **age analysis**
- **surface template planning**

## What Makes This Skill Useful

There are a few design choices that make this skill more practical than a loose notes folder:

- It routes from the user's **current artifact**, not from an idealized starting point.
- It distinguishes **single-subject** SurfStat work from **group-level inference**, so descriptive plots and GLM results do not get mixed together.
- It includes command examples for **Docker-based CIVET execution**.
- It keeps workflow notes in one place and helper scripts/templates in another.
- It includes validation work from a real local project, including MATLAB / SurfStat handoff, QC notes, and example outputs.

## Repository Layout

```text
SKILL.md
agents/
references/
scripts/
Test/
```

### `SKILL.md`

The main entrypoint for the skill.  
This file contains the routing logic, top-level workflow, and branch-specific rules.

### `references/`

Focused operating notes for specific domains, including:

- CIVET input preparation
- running CIVET
- outputs and troubleshooting
- QC
- SurfStat / MATLAB workflows
- surface template creation

### `scripts/`

Helper scripts and MATLAB templates, including utilities for:

- scanning inputs and outputs
- generating subject id files and glimfiles
- QC reporting
- single-subject SurfStat sanity checks
- group GLM / repeated-measures / age-analysis templates

### `Test/`

A worked example area from local development and validation.

This folder contains example CIVET outputs, generated MATLAB scripts, summary figures, and handoff artifacts used while developing and testing the skill. It is helpful as a reference, but it is **not required** for installing the skill.

## Installation

Clone this repository and place it under your Codex skills directory as:

```text
~/.codex/skills/civet-pipeline
```

If you already have a local skill directory, you can copy the repository contents into that folder instead.

## Expected Environment

Depending on the branch being used, the skill may expect some or all of the following:

- a CIVET Docker image such as `mcin/civet:2.1.1`
- local CIVET outputs or raw MINC inputs
- MATLAB and SurfStat for vertex-based analyses
- optional CBRAIN-exported CIVET results

The skill is written to degrade gracefully: if the user only has outputs, it will not insist on rerunning CIVET; if the user only wants SurfStat work, it can route directly there.

## Example Use Cases

- "Generate the Docker command to run CIVET on this subject."
- "Check why this CIVET job failed."
- "Read this `verify/` folder and help me do QC."
- "Make a SurfStat glimfile from these thickness files."
- "Do a single-subject sanity check in MATLAB."
- "Prepare a group-level age analysis template."
- "Plan average surface template creation for my cohort."

## Scope Notes

- This repository is a **Codex skill**, not the CIVET software itself.
- It does **not** replace CIVET, SurfStat, MATLAB, or MINC tools.
- It does provide the routing, templates, helper scripts, and reference structure needed to operate those tools more reliably.

## If You Are New To The Repo

Start with:

1. [`SKILL.md`](./SKILL.md)
2. the relevant file in [`references/`](./references)
3. the matching helper or MATLAB template in [`scripts/`](./scripts)

That is the intended flow of the project.
