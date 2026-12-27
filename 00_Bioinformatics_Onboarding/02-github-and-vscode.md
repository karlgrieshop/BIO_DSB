# 2. From GitHub to VS Code

This page shows how a project moves from a website to files you can open and
edit on your computer.

## Before you begin

You will need:

- A GitHub account if your course asks you to use GitHub. Use an email address
  you can keep access to, and follow any course or University account guidance.
  [Create a GitHub account](https://github.com/signup) if you do not already
  have one.
- VS Code, available from the [official download page](https://code.visualstudio.com/download).
- Git, available from [git-scm.com](https://git-scm.com/downloads). Windows
  users can install [Git for Windows](https://git-scm.com/download/win), which
  includes Git Bash. On macOS and Linux, Git may already be installed.

Install software only if you are allowed to do so on your device. The
[VS Code getting-started guide](https://code.visualstudio.com/docs/introvideos/basics)
shows the current interface.

## Find a repository and make a local copy

1. Sign in to GitHub in your browser and open the repository your module or
   supervisor has directed you to.
2. Read the repository description and any README instructions. A public
   repository is visible to others; do not put private data in a public
   project.
3. If you need your own GitHub copy for an exercise, use **Fork** only when
   appropriate for the course. A fork is a GitHub copy linked to the source
   repository. Ask the module team if you are unsure whether to fork or create
   a separate repository.
4. To download a working copy, select **Code**, copy the HTTPS URL, and in a
   terminal move to the parent folder where you want the project stored. Then
   run:

   ```bash
   git clone https://github.com/OWNER/REPOSITORY.git
   ```

   Replace the example URL with the repository's URL. Cloning creates a new
   folder containing the project. You can also use VS Code's **Clone
   Repository** command or GitHub Desktop if that is easier.

5. In VS Code, choose **File → Open Folder** and select the new project folder.
   Opening the folder (rather than just one file) helps VS Code and Copilot
   understand the project context.

If Git asks you to authenticate, use the sign-in flow offered by Git or your
approved credential manager. **Do not put a password or token in a command,
file, screenshot, chat, or repository.** Ask your course team or IT support if
the approved sign-in method is unclear.

If you later want password-free GitHub access from your **local computer**, you
can optionally set up an SSH key by following
[GitHub's official SSH key guide](https://docs.github.com/en/authentication/connecting-to-github-with-ssh).
This is not required for the steps above, and a local GitHub key is not a
University/Hali login credential.

## A simple mental model

| Place | What it is |
| --- | --- |
| GitHub in your browser | The hosted repository and its history |
| Project folder on your computer | Your local working copy |
| VS Code | A way to view and edit files in that folder |
| Git | The tool that records changes and synchronises them |

Editing a local file does not automatically change the copy on GitHub. You
will learn how to review, record and share changes in
[Git basics](05-git-basics.md).

## Check before you edit

- Confirm you opened the intended folder and repository.
- Look at the README and any project-specific instructions.
- Do not commit passwords, access tokens, private keys, identifiable personal
  data, or research data unless you have explicit approval and a suitable
  private, approved location.
- If VS Code asks whether you trust a folder, proceed only if you recognise
  and trust its source. A trusted workspace can run project tasks and tools.

## Official references

- [GitHub: About repositories](https://docs.github.com/en/repositories/creating-and-managing-repositories/about-repositories)
- [GitHub: Fork a repository](https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/working-with-forks/fork-a-repo)
- [VS Code: Source control with Git](https://code.visualstudio.com/docs/sourcecontrol/overview)
