# CIVET Pipeline Skill

A Codex skill for operating CIVET neuroimaging pipeline projects end to end.

It supports:

- CIVET input preparation and command generation
- output auditing and troubleshooting
- QC review and summary reporting
- SurfStat / MATLAB handoff
- single-subject sanity checks
- group GLM planning
- age-analysis routing
- average surface template planning

## Repository Structure

```text
SKILL.md
agents/
references/
scripts/
```

- `SKILL.md` contains the top-level workflow and routing logic.
- `references/` contains focused operating notes for specific tasks.
- `scripts/` contains helper scripts and MATLAB templates.
- `agents/` contains skill agent metadata.

## Install Locally

Clone this repository and place the directory under your Codex skills path, or copy the folder contents into:

```text
~/.codex/skills/civet-pipeline
```

## Notes

- The skill is designed to route from the user's current artifact rather than assuming every task starts from raw input data.
- For from-scratch CIVET runs, the skill includes Docker-based `CIVET_Processing_Pipeline` examples.
- For SurfStat work, the skill distinguishes `single subject` from `group` workflows so that sanity checks and inferential statistics do not get mixed together.
