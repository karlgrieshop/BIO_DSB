# 6. UEA network and Hali HPC access

Some course activities may require a University account, multi-factor
authentication (MFA), a University VPN, or access to **Hali**, UEA's
high-performance computing (HPC) service. These arrangements can change
between cohorts. This page is a checklist, **not confirmation that an account
has been created or access granted**.

## Check what applies to you

Before connecting, use the current instructions from your module team and the
University:

- [UEA IT Service Desk](https://www.uea.ac.uk/about/university-information/it-services/it-service-desk)
- [UEA VPN information for students, postgraduate researchers and visitors](https://my.uea.ac.uk/divisions/it-and-computing-services/service-catalogue/network-and-telephony-services/vpn-services/vpn-for-student-pg-research-and-visitors)
- [UEA multi-factor authentication](https://www.uea.ac.uk/about/university-information/it-information/mfa)
- [Hali HPC support](https://www.uea.ac.uk/groups-and-centres/research-and-specialist-computing/high-performance-computing/support)

The original onboarding material linked UEA's
[VPN guidance for non-managed devices](https://my.uea.ac.uk/divisions/it-and-computing-services/service-catalogue/network-and-telephony-services/vpn-services/vpn-for-non-managed-devices)
and referred to GlobalProtect. Treat that page and client name as a historical
starting point only: confirm the current VPN service and setup steps on the
official UEA VPN page above or with the IT Service Desk before installing or
connecting. A VPN or MFA may be required depending on your location and the
service; follow the current instructions rather than assuming either is
always required.

Confirm with your module team:

- whether your course currently uses Hali and which activities require it;
- whether you have been granted a Hali account and any project or group access;
- which VPN, connection method, login host and job-submission procedure to
  use; and
- where to find current training, storage and data-handling rules.

UEA's current Hali support page identifies `hali.uea.ac.uk` in its support
checklist and refers to the standard UEA username and password. Treat this as
support information, not a complete connection guide or a guarantee that
your account has access; confirm the current procedure with your module team.

## Conditional SSH example

Use this example only after the module team or Hali support confirms that you
have an active Hali account, are authorised to connect, and should use this
login host. If current UEA instructions require a VPN, connect to the
approved VPN first and complete MFA as prompted.

Open a terminal **on your own computer** (for example, VS Code's terminal) and
run:

```bash
ssh <UEA-username>@hali.uea.ac.uk
```

Replace `<UEA-username>` with your own UEA login name, omitting the angle
brackets—for example, if your confirmed username were `abc12xyz`, type
`ssh abc12xyz@hali.uea.ac.uk`. Do not use the example username as your own.
Use the username format specified by current UEA/Hali instructions; do not
assume it is your email address.

The command starts a connection from your **local** computer to the **remote**
Hali system. If asked to verify the server's identity on first connection,
follow current UEA instructions to check the host key/fingerprint before
accepting it. At a password prompt, type your UEA password only if the prompt
is expected; the characters usually do not appear while you type. Complete
MFA only for a sign-in you initiated. Never include a password in the SSH
command or share it with Copilot.

After a successful login, commands you type in that terminal run on Hali, not
on your laptop. Files in your local folders are not automatically available
there, and remote files are not automatically copied back to your computer.
Follow current Hali guidance for moving files and running jobs; do not run
analyses on a login node unless explicitly permitted. When you are finished,
type `exit` and press Enter to end the remote session and return to your local
terminal. If the login hangs or fails, check the approved VPN and account
instructions and contact support; do not repeatedly approve unknown host keys
or paste credentials into commands.

Older course materials may mention a particular shared account setup, login
command, interactive queue, software path or access-token method. **Do not
assume those details are still current.** Get the current instructions before
connecting, and do not run analyses on a login node unless current HPC
guidance explicitly allows it.

## Keep credentials and data safe

- Use only the access method currently approved by UEA and your module.
- Enter your UEA password only into the expected secure sign-in prompt. Never
  send it to another person, Copilot, or a command line as part of a command.
- For GitHub from Hali, see the
  [HTTPS authentication guide](../09_Group_projects_{004}/01-github_review.md#hali-https-and-a-personal-access-token).
  Prefer entering your token at Git's interactive prompt. The historical
  token-in-remote method exposes credentials in Git configuration and
  potentially in terminal history; the guide explains its risks.
- Keep research data in approved storage. Do not move it to a personal device,
  public GitHub repository or AI service unless you have explicit permission.
- If access fails, use the official support channel and share diagnostic
  details only as directed. Never include passwords, tokens or private keys
  in a support request.

If Hali is not available for your activity yet, continue with the pages that
do not require it and ask the module team about the current arrangement.

For recommended GitHub SSH setup on your **local** computer, see the
[GitHub review](../09_Group_projects_{004}/01-github_review.md#local-computer-ssh-key).
This is not a Hali login method and does not replace UEA's current HPC
instructions.
