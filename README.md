# Dirty Tricks

Dirty Tricks automatically creates and updates redirect macros for Rogues and Hunters so your threat-transfer abilities always point to the right target with minimal setup.

## What It Does

- Creates and maintains redirect macros for:
  - Tricks of the Trade (Rogue)
  - Misdirection (Hunter)
- Detects tanks in party and raid groups and updates targets automatically.
- Supports solo Hunter play by using your pet as a redirect target when appropriate.
- Allows forcing a specific target through settings, quick-select buttons, target selection, or slash commands. The forced target is saved per character and cleared when you leave the group.
- Supports Delves by redirecting to your pet or the Delve companion when no tank is found. This can be turned off.
- Shows the current targets in a settings window that updates while it is open.
- Provides a minimap icon for quick access to settings.

## Slash Commands

Commands work in upper or lower case. A mistyped command shows the help.

- `/dirtytricks` - Toggle the settings window.
- `/dirtytricks help` - Show command help.
- `/dirtytricks toggle` - Enable or disable the addon behavior.
- `/dirtytricks settank <name>` - Force a specific tank name for this character.
- `/dirtytricks cleartank` - Clear forced tank and return to auto-detection.
- `/dirtytricks minimap` - Toggle minimap icon visibility.
- `/dirtytricks delve [on|off]` - Turn Delve functionality on or off, or toggle it when neither is given.
- `/dirtytricks debug` - Print current detection and macro debug details.

## Version

Current release: 2.1.1

## License

MIT License. See `LICENSE`.
