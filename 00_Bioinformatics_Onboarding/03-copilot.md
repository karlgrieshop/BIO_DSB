# 3. Use Copilot thoughtfully

Copilot can explain an unfamiliar file, suggest code, and—depending on your
plan, editor and settings—propose changes to one or more files. Treat it as an
assistant, not as an authority or a substitute for learning.

## Get started

In VS Code, sign in to GitHub and follow the current
[Copilot IDE quickstart](https://docs.github.com/en/copilot/get-started/quickstart-for-using-github-copilot-in-your-ide).
You need an eligible Copilot plan or access provided by your institution.
Availability and interface labels can change, so use the instructions shown
for your account and current version of VS Code.

Start with a question that does not change files. For example:

> Explain what this function does in plain language. Define any technical
> terms, and do not edit files or run commands.

You can ask Copilot to explain an error, outline a concept, or help you plan
what to try next. Asking for an explanation is often a better first step than
asking it to write a complete analysis.

## A safe first editing exercise

Some VS Code chat workflows can suggest edits to files. Newer **agent mode**
workflows can plan a task, choose files to change, edit multiple files, and
suggest or run terminal commands. The exact controls depend on the editor,
account and settings. See
[GitHub's current guide to agent mode](https://docs.github.com/en/copilot/how-tos/copilot-in-your-ide/use-copilot-agents/use-agent-mode).

Try an edit in a practice file that you create yourself—not in an original
course file:

1. In VS Code, create a new folder called `copilot-practice` somewhere outside
   your course folders and research projects. Open that folder in VS Code.
2. Create a new file in it called `practice.md` and type or paste this
   deliberately imperfect sample text:

   ```markdown
   # Practice notes

   This folder contain three example files.
   The numbers in this example are made up.
   ```

3. Save the file. Open Copilot Chat and ask it to edit **only**
   `practice.md`. For example:

   > I am a beginner. In this practice folder only, correct the grammar in
   > `practice.md`. Keep its meaning unchanged. Do not edit or create any other
   > files, do not add facts or data, and do not run terminal commands. Explain
   > each proposed change in plain language and let me review before applying
   > it.

4. Read the proposed diff. Check that only `practice.md` changed, that the
   meaning stayed the same, and that you understand each edit. Accept only the
   changes you want; otherwise reject them or edit the file yourself.
5. Re-read the saved file. If the changes are unclear, ask Copilot to explain
   them without editing, or restore your original sample and try again.

The practice file is disposable. Do not attach research data or real course
content to this exercise. If you do not see a reviewable proposal, stop and
check the current VS Code/Copilot instructions rather than enabling broader
permissions just to complete the exercise.

## Optional: multi-file agent workflows

Agent tools may have broader capabilities than a simple chat answer. Before
using them:

1. Use a separate practice folder, never an original course or research
   project. Make disposable copies of any files you want to use.
2. State exactly which practice files may change and what must not change.
3. Read every proposed terminal command before approving it. Do not approve a
   command you cannot explain; ask Copilot or a person to explain it first.
4. Review **every changed file** and the full diff. Reject or undo changes
   that are wrong, unexplained or outside the requested scope.
5. Run relevant tests or checks where possible, and ask a human to review
   consequential scientific or computational work.

For more about reviewing Copilot's work, see
[reviewing AI-generated code](https://docs.github.com/en/copilot/responsible-use-of-github-copilot-features/responsible-use-of-github-copilot-code-completion).

## Privacy and research data

Do not enter passwords, access tokens, private keys, patient or participant
information, unpublished sensitive data, or confidential code into an AI
assistant. This applies even when the project folder is private: prompts and
context may be processed by a service outside your computer. Follow your
supervisor's, funder's and University's rules before using AI with research
material.

Review the current
[Copilot privacy settings](https://github.com/settings/copilot) and
[GitHub's data-usage policy](https://blog.github.com/news-insights/company-news/updates-to-github-copilot-interaction-data-usage-policy/).
GitHub announced that, from April 24, 2026, interaction data from Copilot
Free, Pro and Pro+ users may be used to train and improve models unless the
user opts out in settings; the announcement says Business and Enterprise
users are not affected by that change. Policies can change, and institution
plans may be managed differently, so check the current settings and ask your
institution if you are unsure. Even when training is disabled, do not submit
information you are not authorised to share with the service.

## Remember

Copilot can produce plausible but incorrect code, commands, explanations,
citations and biological interpretations. Check facts against trusted
documentation, test code on suitable examples, and preserve the original
research question and analysis plan. You are responsible for what you accept
and use.
