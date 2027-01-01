@AGENTS.md

# Handing work to Copilot (Claude only)

If you are GitHub Copilot, skip this file: you are the one doing the task. Never start `copilot` yourself.

The user pays for Copilot Pro and wants simple work done there to save Claude usage. Hand over suitable tasks without being asked.

**Hand over** when the task fits in a short brief, touches about three files or fewer, and is easy to check. For example:
- a new settings checkbox that follows an existing one
- wording, help text, README and changelog entries
- version number updates the user asked for
- removing unused code the user has named

**Keep** design decisions, bugs with an unknown cause and changes across many files. Also keep:
- tank detection, Delve inspection and macro updates
- releases, tags and the GitHub workflow

Do an edit of a few lines yourself. Writing the brief and checking the result would cost more.

## How
1. Run `git status` first. Don't hand over files with uncommitted changes, and don't edit while Copilot is working.
2. Write the brief: the goal, the exact files, what must not change, and how to tell it's done. Don't read whole files just to write it; Copilot can read them.
3. Run it from the project root in PowerShell, with a 10-minute timeout:

```powershell
$task = @'
<brief>
'@
copilot -p $task -s --no-ask-user --model auto --max-ai-credits 30 --allow-tool=write
```

4. Check `git diff`, not Copilot's summary. Confirm that every game API call it added exists. Fix small problems yourself. If the result is wrong, send one corrected brief, then take the task back.
5. Tell the user what Copilot did and what you checked.

These options don't approve commits or pushes. Never add `--allow-all` or `--yolo`.

## In the cloud
Copilot is only on the user's PC. If the `copilot` command is missing, as in a cloud thread:
- Do the main work yourself. Don't install Copilot or ask for a sign-in.
- Leave out only simple, separate extras that fit the "Hand over" list, and only if the work is complete and correct without them.
- End your reply with "Ready for Copilot": one ready-to-paste brief per extra, written as in step 2, naming the project and branch. Tell the user to paste it into a Code session on their PC. If there are none, leave this out.

## If it fails
If it exits with an error, run it again without `-s`, which hides messages such as a missing sign-in. If Copilot isn't signed in or is out of credits, say so in one line and do the task yourself.
