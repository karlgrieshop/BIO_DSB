# BIO-7051B teaching repository

## Purpose and audience

- This repository brings the Data Science and Bioinformatics MSc module
  together as a navigable GitHub repository of workshop guides and code.
  Students range from complete beginners to aspiring bioinformaticians.
- Support computational thinking, reproducibility, ethical conduct and clear
  communication alongside practical bioinformatics. Explain unfamiliar
  terms, commands, paths and expected outputs without assuming prior knowledge.
  Encourage students to inspect and understand AI suggestions and results.
- Keep guides approachable and self-contained, with clear prerequisites,
  objectives and links. Preserve opportunities for students to think, try and
  troubleshoot; do not silently turn an exercise into a completed answer.
- The `00_Biostats_basics/` material is an optional future reference, not a
  workshop or required pre-work; its content is not on the module's final test.
  Do not expand its scope or imply it is assessed without approval.

## Maintaining teaching materials

- Make focused changes that respect each workshop's learning objectives,
  instructor-provided material and existing style. Keep Markdown navigation,
  scripts, paths and prerequisites consistent. Leave placeholder workshops
  alone unless asked to populate them.
- Do not change core analytical logic, statistical definitions, sample
  grouping, biological contrasts or interpretation without explicit approval.
  If something is incorrect or unclear, explain its consequence and propose
  the least disruptive correction; distinguish a code error from a change in
  scientific method.
- Preserve source attribution and licence notices. Do not remove existing
  author credits or contact information. Avoid adding instructor names to
  ordinary guidance or navigation: teaching responsibilities can change.
- Clearly distinguish supplied, simulated and external data; record relevant
  inputs, reference versions, sample order, filters and outputs. When reporting
  results, give the relevant counts and denominators. Do not compare mismatched
  assay backgrounds or study universes without explaining the consequence.
- Use standard, established bioinformatics tools where appropriate, and
  document versions, parameters and working directories. Preserve existing
  statistical conventions unless inappropriate; explain the issue and obtain
  approval before changing a scientific method.
- Avoid unnecessary new languages, frameworks and file formats. Keep comments
  and READMEs accurate and concise. Check local links and run relevant,
  appropriately scoped tests after changes; state what could not be verified.

## Data, privacy and local work

- Develop and review changes locally where possible. Do not assume access to
  UEA services, teaching datasets or an HPC cluster. Confirm current account,
  VPN, software and shared-path details rather than inventing them.
- Never request, capture, expose or commit passwords, tokens or private keys.
  Do not put credentials in commands, URLs, scripts, logs or AI prompts.
  Follow university data policies; do not upload sensitive, personal or
  unpublished data to GitHub or AI services without authorisation.
- Keep large inputs, generated HPC outputs and exploratory work untracked
  unless explicitly intended for the repository. Do not modify or regenerate
  unrelated outputs. `side/` is Git-ignored optional material: do not assume
  it is available in a clone or make it tracked without explicit approval.
- Make data handoffs explicit: document required inputs, relative paths and
  which outputs need transferring for local R analysis. Where transfer is
  needed, provide a user-run `scp` command with explicit source and
  destination paths; passwords are entered interactively, never automated.

## HPC and SLURM safeguards

- Keep scripts readable and suitable for learners to adapt. Put resource
  requests and log paths in `#SBATCH` headers, and inputs and scientific
  settings in a clearly identified configuration section. Explain the
  working directory, inputs, outputs and submission command in the guide.
- Prefer submission from the repository root where the workshop supports it;
  otherwise follow the workshop's documented working directory. Do not assume
  a batch script runs from its original file location: SLURM may execute a
  spool copy. Ensure log directories exist before submission.
- Before changing or submitting a job, check the relevant Git state,
  reference versions, inputs, outputs, software, resource requests and existing
  logs. Do not guess unavailable paths, partitions or modules. Let SLURM
  allocate compute nodes unless the user explicitly requests a particular node.
- Never delete, overwrite or regenerate existing results without explicit
  approval. Keep failed logs while diagnosing problems; remove superseded logs
  only after a successful replacement and explicit approval. Avoid deleting
  existing environments or intermediate data as an implicit setup step.

### Submission and monitoring protocol

Before submitting **any** SLURM job, present the exact command, required
inputs and paths, expected outputs, relevant biological and sample-order
assumptions, and remaining uncertainty. Submit only after the user explicitly
approves that specific command.

After an approved submission, check only that SLURM accepted it and that it is
pending or running, using `squeue` and, if useful, `sacct`. Report that initial
state and stop. Do not continuously monitor, inspect job logs, submit dependent
jobs or regenerate results unless the user explicitly requests that follow-up.
Do not assume email notifications are configured.
