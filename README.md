# Dirty Tricks

Dirty Tricks automatically creates and updates redirect macros for Rogues and Hunters so your threat-transfer abilities always point to the right target with minimal setup.

## What It Does

- Creates and maintains redirect macros for:
  - Tricks of the Trade (Rogue)
  - Misdirection (Hunter)
- Detects tanks in party and raid groups and updates targets automatically.
- Supports solo Hunter play by using your pet as a redirect target when appropriate.
- Allows forcing a specific target from the settings window or with slash commands. The forced target is saved per character and cleared when you leave the group.
- Supports Delves by redirecting to your pet or the Delve companion when no tank is found. Turn off Delve support to disable this.
- Shows who your macro points at in a settings window that updates while it is open.
- Provides a minimap icon for quick access to settings.

## Settings Window

Open it with `/dirtytricks` or the minimap icon. Hover over an option to see what it does.

The top of the window shows who your macro points at, with a tag:

- **Auto** - The addon picked the target.
- **Forced** - You picked the target.
- **Off** - The addon is disabled, so the macro stays as it is.

**Choose your target**

- **Auto** - Use the tank found in your group.
- **Tank names** - Force one of the detected tanks.
- **My target** - Follow whoever you have targeted when you press the macro.
- **Or type a name** - Force any player, then click Set or press Enter. Type `focus` to use your focus target.

With no tank in your group, a living Hunter pet or the Delve companion is used before a forced target.

**Tank detection**

- **Prefer the tank on my side of the raid** - Put tanks in odd or even raid groups first, matching your own group. Off by default.
- **Delve support** - Use your companion in Delves when there is no tank. On by default.

**General**

- **Enable Dirty Tricks** - Keep your macro up to date.
- **Show minimap icon** - Show or hide the minimap icon.
- **Show chat messages** - Announce target and macro changes in chat.

## Slash Commands

Commands work in upper or lower case. A mistyped command shows the help.

- `/dirtytricks` - Toggle the settings window.
- `/dirtytricks help` - Show command help.
- `/dirtytricks toggle` - Enable or disable the addon behavior.
- `/dirtytricks settank <name>` - Force a specific tank name for this character.
- `/dirtytricks cleartank` - Clear forced tank and return to auto-detection.
- `/dirtytricks minimap` - Toggle minimap icon visibility.
- `/dirtytricks delve [on|off]` - Turn Delve support on or off, or toggle it when neither is given.
- `/dirtytricks debug` - Print current detection and macro debug details.

## Version

Current release: 2.2.0

## License

MIT License. See `LICENSE`.
