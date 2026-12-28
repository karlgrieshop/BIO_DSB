# 5. Git: save and share changes

Git keeps a history of changes to files. It is useful for seeing what changed,
returning to a known version, and sharing work. It does not replace backups,
and it does not automatically upload every edit.

## Three everyday ideas

- **Working tree:** files you are currently editing.
- **Commit:** a named snapshot of selected changes in your local history.
- **Push:** send commits to a remote repository, such as your GitHub repo.

You can first explore the status without changing anything:

```bash
git status
```

It shows which files Git notices have changed. To inspect edits to tracked
files, use:

```bash
git diff
```

## The basic save-and-share cycle

For a project where you have permission to contribute:

1. Check `git status` and review the changes.
2. Stage only the file or files you intend to include:

   ```bash
   git add path/to/file
   ```

3. Check `git status` again. If the staged list is right, record a short,
   meaningful commit:

   ```bash
   git commit -m "Summarise the change"
   ```

4. If you are working on your own remote repository and are ready to share,
   send the commit:

   ```bash
   git push
   ```

Your repository may need an initial setup or a different workflow. Follow its
instructions rather than assuming these commands apply unchanged.

## When something unexpected happens

Stop before trying to fix it. Read the message, check `git status`, and ask
for help. Do not use `git push --force`, `git reset --hard`, or deletion
commands as a routine fix: they can discard work or overwrite history. Avoid
putting a token in a remote URL, where it can be exposed; never commit
credentials. See the [authentication guide](../09_Group_projects_{004}/01-github_review.md)
for local SSH and Hali HTTPS access.

For current Git guidance, see
[GitHub's Git documentation](https://docs.github.com/en/get-started/using-git/about-git)
and [VS Code source control](https://code.visualstudio.com/docs/sourcecontrol/overview).
