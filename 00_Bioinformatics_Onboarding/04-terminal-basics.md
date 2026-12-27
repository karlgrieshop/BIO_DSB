# 4. A first look at the terminal

This is a short orientation, not a full command-line course. The command-line
workshop is the place to practise and ask questions. You can read this page
without running any command.

## What is a terminal?

A terminal is a text window where you type instructions for your computer.
The terminal inside VS Code is convenient, but the same basic ideas apply to
other terminal applications. A command usually acts on the folder you are
currently in, called the **working directory**.

## A few commands to recognise

| Command | What it does |
| --- | --- |
| `pwd` | Prints the current folder's path |
| `ls` | Lists items in the current folder |
| `cd folder-name` | Moves into a folder |
| `cd ..` | Moves up to the containing folder |
| `mkdir practice` | Creates a folder named `practice` |
| `touch notes.txt` | Creates an empty file (on common Unix-like shells) |

Commands can differ between shells and operating systems. If a command does
not work, stop and ask rather than trying random alternatives. Pressing the
Tab key may complete a file or folder name; it does not replace checking the
result.

## Handle files carefully

Commands such as `cp` (copy) and `mv` (move or rename) change files. `rm`
removes a file and may bypass the recycle bin. Never practise with valuable
data, and do not run a command containing `rm -r` or `rm -rf` unless an
instructor has explained the exact effect and you are certain of the target.

Before running a command:

- Check where you are with `pwd`.
- Check the names in that folder with `ls`.
- Read the command and any paths it uses.
- Do not paste commands from a web page or AI response without understanding
  them.

The `~` symbol often means your home folder. A dot `.` often means the current
folder, and `..` means its parent. Paths with spaces may need quotation marks.
Your instructor can show the exact syntax for your shell.

## More practice

Use the command-line workshop for hands-on navigation, file operations, and
course-specific command-line practice. For additional reference, the
[official Git Bash documentation](https://gitforwindows.org/) may help
Windows users; macOS users can consult
[Apple's Terminal User Guide](https://support.apple.com/guide/terminal/welcome/mac).
