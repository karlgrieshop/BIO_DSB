# Set up your group project

[Group projects](README.md) | [GitHub review](01-github_review.md)

One group member creates the repository on GitHub; the rest work in their own
clones of that **same** repository. Agree roles, communication and how changes
will be reviewed. Check the current assessment instructions before starting:
the [assessment brief](03_assessment-brief.md) is a draft and its dates,
weighting and other details have not been confirmed.

## 1. Create a private repository

1. Sign in at [github.com](https://github.com/), choose **New repository**,
   enter an agreed name and select **Private**. Initialising it with a README
   makes the first clone straightforward.
2. In the repository's **Settings → Collaborators** (or **Collaborators and
   teams**), invite each group member and the module organiser,
   GitHub user **`karlgrieshop`**, as collaborators. Each invited person must
   accept their invitation. Confirm the current required access with the
   teaching team.
3. Share the repository's owner/name and agree how to divide tasks. A private
   repository is not a licence to upload sensitive or restricted data.

## 2. Clone and configure access

From the repository page, choose **Code** and copy the appropriate URL:

- **Your computer:** use SSH after setting up your local GitHub key.
- **Hali:** use HTTPS and a GitHub personal access token at the interactive
  prompt. Hali access and VPN setup are covered in
  [onboarding](../00_Bioinformatics_Onboarding/06-uea-and-hpc.md).

Follow the [GitHub review](01-github_review.md) for key creation, HTTPS token
setup, clone and remote commands. Do not embed tokens in remote URLs.
Clone into a suitable local folder or authorised Hali working directory. If
using both, repeat the clone separately: edits do not automatically appear on
the other computer.

## 3. Organise and document the work

Use a clear README describing your question, data, methods, dependencies,
how to reproduce the analysis and where to find scripts and results. Organise
directories and annotate code so another person can follow the work; do not
commit passwords, tokens, private keys or restricted data. Agree who will work
on each part and review changes before committing and pushing.

Keep a team code of conduct, meeting notes and attendance record. These can
help resolve participation concerns; see the
[BIO teamwork policy summary](04_BIO-groupwork-policy.md). Consider also
using GitHub issues or a shared log to coordinate tasks.

The [project ideas](00-group_project_ideas.md) are starting points. Confirm
your question, feasibility, deadlines, submission requirements and current
marking criteria with the teaching team; the draft brief is not a
substitute for the current one.
