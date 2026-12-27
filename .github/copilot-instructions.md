# Reproductive_Fst workflow instructions

## Scientific and coding safeguards

- Work conservatively on scientific code and analyses. Do not change core
  analytical logic, statistical definitions, sample grouping, biological
  contrasts or interpretation without explicit approval.
- Preserve the order of the 28 sperm/egg BAMs. Treat
  `03_Popoolation2/outputs/bam_file_order.txt` as authoritative and verify it
  before CMH or BayPass interpretation.
- Preserve provenance when data are merged across studies: make input sources,
  matched universes, filters, exclusions, numerators and denominators explicit.
- Prefer existing project conventions for Fisher's exact enrichment tests,
  two-sample permutation tests, bootstrap means and confidence intervals.
  If a convention is statistically inappropriate, explain the issue and use
  the least disruptive correct fix only after approval.
- Do not compare groups across mismatched universes or assay backgrounds
  without clearly stating the consequence.
- Prefer auditable intermediate tables and explicit repository-relative paths.
  Keep READMEs and necessary inline comments accurate, minimal and
  reviewer-friendly.
- Avoid new languages, frameworks or data formats unless the existing project
  style clearly justifies them.

## Local development and analysis

- Develop, review and version-control code locally. Keep large inputs, HPC
  outputs and exploratory work untracked unless the project explicitly tracks
  them.
- Run local R/RStudio analyses only after their required HPC outputs have been
  copied into the same relative paths in the local clone. Use the tracked local
  scripts and stage READMEs as the source of truth.
- When creating a script that generates large data files, add its generated
  input/output paths to `.gitignore`, retaining tracked `.gitkeep` placeholders
  where needed. If generated HPC outputs are direct inputs to local R analysis,
  document the explicit repository-relative files to transfer into the local
  clone.
- Do not automate, capture, request or expose passwords. When transferring
  selected HPC outputs to the local machine, provide a user-run `scp` command
  with explicit source and destination paths; the user enters their password
  interactively.

## HPC execution and troubleshooting

- Keep workflows runnable and reviewable by expert scientists: normal job
  submission should be `sbatch path/to/script.sh` from the repository root.
  Put resource requests, job names and log paths in `#SBATCH` headers;
  put dataset paths and scientific settings in a clearly labelled script
  configuration section, not long submission-time environment overrides.
- Follow existing SLURM script conventions. Prefer a short, annotated
  dataset-specific entry script calling shared analytical code over copying
  analysis logic or introducing a configuration framework. Explain purpose,
  inputs, outputs and the one-line command succinctly in the stage README.
  Keep exploratory workflows visibly labelled and separate from production;
  do not promote them or change scientific defaults without approval.
- Run SLURM commands from the repository root. Check Git state, reference and
  annotation versions, inputs, outputs, modules/executables, and existing
  SLURM stdout/stderr before changing scripts or submitting jobs.
- Request a valid SLURM partition only when necessary; never select a compute
  node unless the user explicitly directs it. Let SLURM allocate the node.
- Do not delete, overwrite or regenerate an existing result without explicit
  approval. Prefer explicit failures and clear diagnostics over guessed fixes.
- Retain failed SLURM stdout/stderr while a replacement is being diagnosed.
  After a replacement job has completed successfully and its expected outputs
  are verified, remove only the superseded failed-job logs when approved by the
  user. Keep the successful job's logs and record a durable failure cause when
  it informs future execution.
- Use the tracked `04_BayPass/scripts/` workflow, not ignored legacy BayPass
  scripts or historical matrices. Build neutral fourfold sites only from a
  GFF3 matching the exact mapping reference; build matrices from
  `CMH_test.sync`; and validate all 28-value pool-size, contrast and covariate
  vectors against the authoritative BAM order. Do not assume pool sizes are
  all 5,000 or that historical covariate order is correct.
- Record durable, reproducible HPC findings in tracked documentation only.

## SLURM submission protocol

Before submitting any SLURM job, present the exact command, required inputs and
paths, expected outputs, biological/sample-order assumptions, and remaining
uncertainty. Do not submit until the user explicitly approves that specific
command.

After submitting an approved job, perform only the initial confirmation that
SLURM accepted it and that it is pending allocation or running, using `squeue`
and, when useful, `sacct`. Report that initial state, then stop monitoring and
call the task complete. The user receives SLURM email notifications and will
return to request inspection when the job completes or fails.

Do not continuously monitor submitted jobs, inspect terminal logs, submit
dependent stages, overwrite results or regenerate outputs unless the user
explicitly requests that follow-up work.
