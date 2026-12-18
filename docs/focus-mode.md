# Focus mode ideas for Umbriel

## Current laptop setup

Press `Super+Alt+F` to hide the bar, pause wallpaper rotation, enable Do Not Disturb and reduce window gaps to 4px. Press it again to restore the previous settings. To bring back the clock while staying in focus mode, use `Super+Shift+B`. Quick capture stays on `Super+N`.

| Wallpaper action | Shortcut |
| --- | --- |
| Browse the active collection | `Super+Alt+W` |
| Next image | `Super+Shift+W` |
| Previous image | `Super+Ctrl+Shift+W` |
| Pause or resume | `Super+Ctrl+W` |
| Link the current image into `~/Pictures/Wallpapers/Favourites` | `Super+Alt+Shift+W` |

Noctalia shuffles every 30 minutes and pauses during fullscreen use. The [laptop configuration](../home-manager/laptop.nix) selects Morning at 06:00, Daydream at 10:00, Retro at 14:00, Dusk at 17:00, Abstract at 20:00 and Midnight at 22:00 local time. Changing the collection updates the pool for the next shuffle. Originals stay in `~/Pictures/Wallpapers`.

Run `umbfetch` in a new shell for the compact planet-themed system summary.

## Other ideas

These are proposals to try one at a time. The goal is to keep the current task and the time visible while reducing interruptions. Keep the wallpaper colours and the existing quick capture workflow.

## 1. Toggle focus mode with Super+Shift+Space

Use the same shortcut to enter and leave focus mode. Start with the laptop display.

- [ ] Turn on Noctalia's Do Not Disturb and maximise the focused window.
- [ ] Keep the clock visible. Hide nonessential bar widgets and show a small indicator that focus mode is on.
- [ ] Keep `Super+N` available for capturing a thought without leaving the task.
- [ ] On exit, restore the previous notification, window and bar settings. Preserve an existing Do Not Disturb setting or an already maximised window. If the original window has closed, leave the new one alone.

**Try it first.** Use `Super+Ctrl+F` to maximise to the edges and turn on Do Not Disturb manually. Leave the bar visible for time awareness. The existing `Super+Shift+B` hides the entire laptop bar, including the clock.

## 2. Give workspaces stable positions

Use the same purpose and subtle icon for each number on every display. Keep empty workspaces visible so the targets stay put. Noctalia currently hides empty workspaces.

| Shortcut | Purpose |
| --- | --- |
| Super+1 | Development |
| Super+2 | Browser and research |
| Super+3 | Notes and planning |
| Super+4 | Communication |
| Super+5 | Personal |
| Super+6 through Super+9 | Temporary projects |

Start by using the numbers consistently before adding any automatic app placement. Keep the existing `Super+Shift+number` shortcuts for moving windows.

## 3. Simplify the bar

| Left | Centre | Right |
| --- | --- | --- |
| Workspace icons | Date and clock | Notifications, network and battery |

Move Bluetooth, tray apps, screenshots and session controls into the control centre where supported. Keep a way to open it. The existing Print shortcuts cover screenshots. Check that battery warnings and the time remain easy to spot on the laptop.

## 4. Reduce unexpected context switches

- [ ] Try changing `input.focus.follows_mouse` from `"sloppy"` to `"off"` so moving the pointer while typing doesn't move keyboard focus. Keep `Super+H/J/K/L` for navigation.
- [ ] Try a slightly faster workspace slide. Keep enough motion to see where the workspace went.
- [ ] Limit visible notification popups to one at a time. Keep the rest in notification history.

## 5. Show one current task

Add a small Noctalia widget with a short action such as **Finish authentication refactor**. Set, replace or clear it from the Noctalia launcher. Hide it when empty and truncate long text before it crowds the clock. Start with manual entry. Consider an optional Todoist connection only if keeping the label current becomes a chore.

## Suggested trial

Try the focus toggle first, then stable workspaces, then the single task reminder. Change one thing at a time. After a few sessions, ask whether it was easier to resume after interruptions, whether the clock stayed useful and whether any important alerts were missed.

Related files include [Umbriel](../nix/umbriel.nix), [Noctalia](../nix/noctalia.nix) and the [desktop colour plan](desktop-colours.md).
