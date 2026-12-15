# Anvil

Everyday Mac tools in one app that lives in your menu bar.

Instead of a separate app for each small job, Anvil has one search bar to reach them and one place for their settings. It runs in the background with an anvil in the menu bar and no Dock icon.

## What it does

**Settings** -- every setting lives in the search bar as a grid of the tools or found by name as you type. Any tool but the search bar can be turned off. While Anvil works, the anvil in the menu bar and wherever something loads either strikes over and over or glows orange and cools, and which one is up to you in the general settings.

**Search bar** -- a bar near the top of the screen that opens over whatever app is in front, which strikes the anvil in the menu bar like a hammer as it opens. It finds apps and quick links as you type, and the apps you open most rise to the top. Typing a command's name such as `define`, `link`, `settings`, `uninstall` or `ai` opens that tool inside the bar, which you can pin so it stays open while you work in other apps. Close the bar and open it again soon and it comes back as you left it with the same page and text (for as long as you set in its settings). Opening an app or a quick link starts it fresh instead and a chat with Claude always comes back however long the bar was closed.

**Quick answers** -- the bar answers some things without opening anything like sums, unit conversions, currency conversions and dates. Sums can mix money and units like `£20 + $15` or `(100 gbp to usd) - 50` and they're worked out in the first currency or unit unless you add `to` and another one. Multiplying two lengths gives you an area, so `150cm * 180cm to m2` comes out in square metres, and `^ 0.5` takes an area back to a length, so you can keep going after a `to` with something like `(3.3m2 ^ 0.5) to cm / 8`. Any amount of money also gets a table under it showing what it comes to in your list of currencies, and you can change that list from the pencil beside the table or from the Launcher settings. Typing `define` looks a word up in the Mac's own dictionary.

**Quick links** -- a quick link is a named web address opened from the bar like an app. A link can hold up to three placeholders such as a search query. Each link can open in an app of your choosing rather than the default browser. Links can be exported to a file and imported again.

**Switcher** -- switches between every window on the current Space rather than every app, or only between the windows of the app in front. Windows are listed by how recently you used them and that order is kept when Anvil restarts. It started as [Hop](https://github.com/emaishoaib/hop), a standalone window switcher.

**Windows** -- snaps the window in front to halves, thirds, corners or the whole screen, either from a shortcut or by dragging it to the edge of the screen.

**Rules** -- do something when something happens like choosing a menu item from a mouse button or quitting an app when another one opens. A rule can work in every app or only in the ones you pick.

**Key swaps** -- trades two keys on the Mac's built-in keyboard and leaves an external keyboard as it is.

**Mouse** -- makes a plain mouse wheel scroll smoothly like a trackpad. Logitech mice also get their speed, wheel and extra buttons set from Anvil, and if Anvil ever loses track of one you can search the bar for `refresh` and it sets every Logitech device up again from scratch just like restarting Anvil would.

**Keep Awake** -- keeps the Mac from sleeping for a while, even with the lid closed if you want.

**AI** -- a quick chat with Claude Code for asking a question and getting the answer right there in the bar, and you can keep asking follow-ups in the same chat. Claude only answers here so it never runs commands, edits files or reaches your MCP servers, and every chat starts in your home folder. Nothing is ever saved, so going back tells you the chat will be discarded and going back again throws it away.

**Screenshots** -- the screenshot shortcut lets you drag over part of the screen from any app and saves the picture straight to the Desktop, named with the 24-hour time first so screenshots sort in the order you took them and the same time with AM or PM after it for reading. A thumbnail then sits in the corner for a few seconds like macOS's own and you can swipe it away, drag it into another app or a Finder folder just like dragging the file itself, or click it and the picture grows into an editor over a dimmed screen. The pencil there lets you mark it up with a pen, arrows, boxes, circles, text, a highlighter, blur and crop in a choice of colours, and saving writes it back over the same file, then shrinks it back into the corner as a thumbnail of the edited picture that you can click to edit again, swipe away or drag out.

**Uninstaller** -- removes an app along with the files it leaves across the Mac. You untick anything you want to keep and the rest goes to the Trash, so a mistake can be undone.

**At a glance** -- the bar's footer shows whether Keep Awake is on and how full your Logitech and AirPods batteries are.

## How it works

**Permissions** -- what Anvil asks for and why:

- **Accessibility** -- to see keys and mouse buttons and move other apps' windows
- **Full Disk Access** -- for the Uninstaller to find every leftover
- **Screen Recording** -- to show window thumbnails in the Switcher and to take screenshots
- **Bluetooth** -- to read AirPods batteries
- **Administrator password** -- when uninstalling an app from the Mac App Store or keeping the Mac awake with the lid closed

**Where settings are kept** -- your settings can live in a folder you choose such as one that syncs between Macs, all in one `settings.json` with a section each for rules, key swaps, the mouse, screenshots, the general settings and tool switches, and windows. A folder that still has the older separate files gets them brought into `settings.json` and moved to the Trash the first time Anvil reads it. Quick links stay on the Mac and move between Macs by exporting and importing them, and so does what Anvil remembers as you use it such as recent windows and how often you open each app.

**What reaches the internet** -- only a few places and only for these things:

- **Currency rates** -- downloaded from a free public exchange rate service at most twice a day then kept on the Mac
- **Quick link icons** -- each quick link's icon is fetched from its own website then kept on the Mac
- **Updates** -- Anvil checks its own website for new versions

**Where AI chats run** -- a chat runs through Claude Code on the Mac and your Claude account, so what you type goes to Anthropic the same way it would from a terminal. Claude Code is told not to keep the session, so once a chat is discarded nothing of it is left on the Mac.

**AirPods batteries** -- macOS doesn't publish each earbud's battery so Anvil reads properties Apple doesn't document and a macOS update could stop them showing.

## Requirements

- **macOS 27** -- to run Anvil
- **Xcode 27** -- to build it
- **Sparkle** -- installs updates and is the only third-party dependency
- **[Claude Code](https://claude.com/claude-code)** -- for the AI tool

## Building

The Xcode project is generated from `project.yml` using `xcodegen` and isn't committed, and neither is `Config/Release.xcconfig` which holds the Apple development team, the updates host and the Sparkle public key for release builds. Make it by copying `Config/Release.xcconfig.example` and filling it in.

To try a change type `go` anywhere in this repo and pick Rebuild to:

1. Build Anvil in Release
2. Quit the running Anvil
3. Install the new build in `/Applications`
4. Reopen it

The `go` command, its menu and its scripts all come from a private repo shared by all my apps, and the menu needs [gum](https://github.com/charmbracelet/gum) which the private repo installs.

## Releasing

Anvil is released as a DMG from its own website and installed copies update themselves through Sparkle.
