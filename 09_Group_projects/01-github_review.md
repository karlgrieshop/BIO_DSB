# Git and GitHub: a quick review

[Group projects](README.md) | [Onboarding: Git basics](../00_Bioinformatics_Onboarding/05-git-basics.md)

You already have a GitHub account. A **repository** holds files and their Git
history; a **clone** is a working copy on one computer; and a **remote**
connects that clone to GitHub. Your laptop and Hali have separate clones and
authentication settings.

## Local computer: SSH key

An SSH key is usually the easiest way to authenticate to GitHub from your own
computer. This key is for **GitHub**, not your Hali login.

1. Open a terminal on your local computer (Git Bash on Windows). Check for an
   existing key with `ls -al ~/.ssh`; if the directory does not exist, that
   may simply mean you have not created a key yet. **Do not overwrite an
   existing key.**
2. If you need a new key, follow
   [GitHub's key-generation instructions](https://docs.github.com/en/authentication/connecting-to-github-with-ssh/generating-a-new-ssh-key-and-adding-it-to-the-ssh-agent).
   The standard command below creates an Ed25519 key. If asked for a filename
   that already exists, stop and choose another name or ask for help. Use a
   passphrase to protect the private key.

   ```bash
   ssh-keygen -t ed25519 -C "github-key"
   ```

3. Add **only the public key** (normally `~/.ssh/id_ed25519.pub`) to
   [GitHub SSH keys](https://github.com/settings/keys), following
   [GitHub's instructions](https://docs.github.com/en/authentication/connecting-to-github-with-ssh/adding-a-new-ssh-key-to-your-github-account).
   Keep the private key, normally `~/.ssh/id_ed25519`, secret. If you chose
   another filename, use its corresponding `.pub` file.
4. Test with `ssh -T git@github.com`. On the first connection, check the
   fingerprint against
   [GitHub's published fingerprints](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/githubs-ssh-key-fingerprints)
   before accepting it. GitHub's successful greeting says it does not
   provide shell access; the test can exit with status 1 even on success.

Clone a repository you can access with its SSH URL:

```bash
git clone git@github.com:OWNER/REPOSITORY.git
```

Replace `OWNER` and `REPOSITORY` with the actual GitHub owner and repository
name. If your local clone already uses HTTPS, enter its folder and switch
its `origin` to the same SSH URL:

```bash
git remote set-url origin git@github.com:OWNER/REPOSITORY.git
```

## Hali: HTTPS and a personal access token

For this course, GitHub SSH-key access from Hali has not been available, so
use an **HTTPS remote** there. This is separate from using `ssh` to log in to
Hali with your UEA account. Hali and GitHub arrangements can change; confirm
current guidance if the instructions do not match what you see.

1. On GitHub, open **Settings → Developer settings → Personal access tokens
   → Tokens (classic)**, and choose **Generate new token (classic)**.
   Name it, set an expiry, and select `repo` for the required private-repository
   access. A classic token with `repo` scope can access *all* repositories
   your account can access, not just this project. Use the shortest practical
   expiry, keep the token private, and follow any organisation restrictions.
   GitHub shows the token only once; store it in an approved password manager.
   See [GitHub's token instructions](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/managing-your-personal-access-tokens).
2. On Hali, clone the private repository using HTTPS:

   ```bash
   git -c credential.helper= clone https://github.com/OWNER/REPOSITORY.git
   ```

   Replace the placeholders. When Git prompts for a username, enter your
   **GitHub** username; at its password prompt, paste the token, not your GitHub
   password. The token will usually not be displayed. Do not paste it into a
   command, chat or Copilot. The empty `credential.helper` setting avoids
   saving it through a configured Git credential helper for this command.
3. For an existing Hali clone, set its remote to the credential-free URL:

   ```bash
   git remote set-url origin https://github.com/OWNER/REPOSITORY.git
   ```

   Use `git -c credential.helper= pull` or `git -c credential.helper= push`
   for interactive authentication without a stored credential helper.

### Historical token-in-remote method

The original course guide used a remote of the form
`https://USERNAME:TOKEN@github.com/OWNER/REPOSITORY.git` to avoid repeated
prompts. **This stores the token in `.git/config` and can expose it in shell
history, process listings and `git remote -v` output.** A private repository
does not make the token safe. Prefer the interactive method above.

The historical command, run inside the Hali clone, was:

```bash
git remote set-url origin https://USERNAME:TOKEN@github.com/OWNER/REPOSITORY.git
```

`USERNAME` is the GitHub account that owns the token, `TOKEN` is its classic
personal access token, and `OWNER/REPOSITORY` identifies the group repository;
the token owner and repository owner may differ. **Substituting a real token
into this command exposes it in the ways described above.** Never share the
resulting URL, command, terminal history or Git configuration with classmates,
Copilot or a public repository. If a token is exposed, revoke it on GitHub,
replace the remote with the credential-free HTTPS URL shown above, and contact
the teaching team or IT support if needed.

## Review, commit and share

From inside your clone, inspect your work before recording it:

```bash
git status
git diff
git add path/to/file
git diff --cached
git commit -m "Describe the change"
git push
```

Replace `path/to/file` with the file you intend to share. For a first push,
follow the branch instructions Git gives you. Before starting new work, agree
with your group how to incorporate teammates' changes; `git pull` may require
resolving a conflict. Stop and ask for help if unsure. Do not use force-push
or destructive reset commands as a routine fix, and never commit credentials or
data you are not authorised to share.

See [project setup](02-final_project_setup.md) for a private group repository.
