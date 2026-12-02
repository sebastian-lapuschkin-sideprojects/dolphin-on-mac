<div align="center">

<img src="assets/download-dolphin.png" width="128" alt="Dolphin app icon with a download badge">

# Dolphin for macOS

**An unofficial build of KDE's file manager for Apple Silicon Macs.**

[![Version 26.08.3-mac.013](https://img.shields.io/badge/version-26.08.3--mac.013-1d99f3)](https://github.com/sebastian-lapuschkin-sideprojects/dolphin-on-mac/releases/latest) [![Based on Dolphin 26.08.3](https://img.shields.io/badge/based%20on-Dolphin%2026.08.3-1d99f3)](https://apps.kde.org/dolphin/)
[![macOS, Apple silicon](https://img.shields.io/badge/macOS%2014.4%2B-Apple%20silicon-black)](#install)
[![Licence: GPL 3.0 or later](https://img.shields.io/badge/licence-GPL%203.0%2B-green)](LICENSE)
![Status: work in progress](https://img.shields.io/badge/status-work%20in%20progress-orange)

[Why Dolphin](#why-dolphin-on-the-mac) · [Install](#install) · [What's different](#whats-different-on-the-mac) · [What's missing](#whats-missing) · [Known issues](#known-issues) · [What may come](#what-may-come) · [Build it](#build-it)

</div>

---

This is a build of [Dolphin](https://apps.kde.org/dolphin/), the file manager of KDE Plasma, for macOS. It works the way Dolphin does on Linux, with its split view, tabs, editable location bar, filter bar and the terminal that follows you from folder to folder. Where Dolphin depends on Linux-only parts, this build replaces them with macOS-specific extensions, for example Quick Look for thumbnails.

> **Work in progress.** This build is young and has only been tested on a few Macs. Feedback, bug reports and feature requests are welcome as [issues](https://github.com/sebastian-lapuschkin-sideprojects/dolphin-on-mac/issues).

> [!NOTE]
> This is not a KDE project. It is an unmodified Dolphin 26.08.3 plus the patches and plugins in this repository, and it is not made, endorsed or supported by KDE e.V. or by Apple Inc.

## Why Dolphin on the Mac

Finder is fine for browsing, but much of everyday file work is slower in it than it needs to be. Dolphin does these things out of the box, and Finder does not:

- **A terminal inside the window.** F4 opens a shell below the folder view. It starts in the folder you are looking at and follows you when you navigate, and a `cd` in the terminal moves the view along.
- **New files from the context menu.** Right-click and choose *Create New › Text File* (or an empty file, or HTML). Finder can only create folders there.
- **Enter opens, F2 renames.** In Finder, Enter starts renaming, and opening needs Cmd+↓.
- **A location bar you can type into.** The path is shown as clickable segments at the top of the window; the arrow between two segments lists the sibling folders, so you can jump sideways in one click. One click turns the bar into a text field with completion. Finder only has a non-editable path bar at the bottom and the *Go to Folder* dialog.
- **Split view.** F3 shows two folders side by side in one window, and files can be dragged from one side to the other.
- **A filter bar.** Cmd+I narrows down the current folder while you type. Finder's search field starts a search, by default across the whole Mac.
- **Cut and paste.** *Cut* is an ordinary menu entry and shortcut. Finder only offers Cmd+Opt+V after copying.
- **A folder tree.** The Folders panel shows the folder hierarchy as a tree next to the view.
- **Invert selection** and **reopen recently closed tabs.**
- **Remote folders in the location bar.** `sftp://server/path` opens a remote directory like a local one. Finder cannot connect via SFTP.
- **A menu on drop.** When you drop files, Dolphin asks whether to copy, move or link them, instead of deciding by modifier keys.

Finder still has the edge with Quick Look on the space bar and with tags; see [What's missing](#whats-missing).

## Install

<a href="https://github.com/sebastian-lapuschkin-sideprojects/dolphin-on-mac/releases/latest/download/Dolphin-macOS-arm64.dmg"><img src="assets/download-dolphin.png" width="96" alt="Download Dolphin for macOS (Apple Silicon)"></a>

**[Download Dolphin for macOS (Apple Silicon)](https://github.com/sebastian-lapuschkin-sideprojects/dolphin-on-mac/releases/latest/download/Dolphin-macOS-arm64.dmg)**. The SHA-256 checksum is attached to the [release](https://github.com/sebastian-lapuschkin-sideprojects/dolphin-on-mac/releases/latest).

- **Requirements:** a Mac with Apple Silicon (M1 or later) and macOS 14.4 or later. Intel Macs are not supported.
- **Dependencies:** none. Everything Dolphin needs is inside the app or part of macOS, such as Quick Look, Spotlight and the shell.
- **Installation:** open the DMG and drag `Dolphin.app` onto `Applications`.
- **First launch:** the app is signed ad hoc, but it is neither signed with a Developer ID nor notarized, so macOS blocks it after a download. Allow it once in *System Settings › Privacy & Security › Open Anyway*, or remove the quarantine flag:
  ```bash
  xattr -dr com.apple.quarantine /Applications/Dolphin.app
  ```
- **Recommended: Full Disk Access.** Open *System Settings › Privacy & Security › Full Disk Access*, click **+**, choose *Applications › Dolphin*, switch it on, and restart Dolphin (Cmd+Q). Dolphin can then show the contents of its *Trash*, which macOS otherwise hides from apps, and macOS stops asking for access to individual folders and to data of other apps. Because the app is signed ad hoc, macOS treats each update as a new app, so the access has to be granted again after an update.

## What's different on the Mac

Most of Dolphin is unchanged. These are the places where this build works differently from Dolphin on Linux, or where a Mac-specific part replaces a Linux-only one.

### Thumbnails

Pictures (including HEIC, AVIF, JPEG XL and WebP), videos (including iPhone HEVC), audio covers, comics, e-books, OpenDocument and 3MF files use KDE's own thumbnailers. PDF, camera RAW, Microsoft Office, iWork, STL/OBJ/USDZ models and fonts use a new plugin that asks macOS Quick Look, so they look the way Finder shows them. Text and source files show their first page, with syntax highlighting for code, LaTeX and BibTeX. Folders show small previews of their contents, and hovering over a folder steps through them.

### Information panel

*View › Show Panels › Information* shows a large preview of the selected file on the right, with its type, size, dates, location, permissions and owner. On Linux the panel relies on Baloo, KDE's file indexer, which does not run on macOS, so a small stand-in shows the basic file information instead. The shortcut F11 is taken by macOS for *Show Desktop*; use fn+F11 or remove that system shortcut in *System Settings › Keyboard › Keyboard Shortcuts › Mission Control*. When the mouse rests on a folder, the preview steps through the folder's contents, as the folder icon in the view does; KDE's Dolphin shows a still preview there. *Dolphin › Settings… › Interface › Panels › Step through folder contents on hover* or the panel's context menu switches this off.

### Terminal

F4 opens a terminal below the folder view. It starts in the folder you are looking at and follows you when you navigate, as on Linux. The terminal is Konsole's terminal part, bundled with the app. Cmd+C copies the selected text and Cmd+V pastes, as in Terminal.app. *Tools › Open Terminal* (Shift+F4) and *Open Terminal Here* in the context menu open a new window of the Terminal app in that folder.

### Search

The search bar (Cmd+F) finds files and folders by name by going through the folders one by one, like `find` in the terminal, so it does not depend on the Spotlight index. A search for file contents first shows what Spotlight finds in its index, which takes a moment and includes PDF, Office and iWork documents. Spotlight treats several words as separate words that may appear anywhere in a file. [ripgrep](https://github.com/BurntSushi/ripgrep), which comes with the app, then reads every text file below the folder, also where Spotlight has no index, and adds exact matches; in large folders this part can take a while. If ripgrep-all (`rga`) is installed, it is used instead. On Linux, Dolphin can also search with Baloo, KDE's file indexer, which is not available here.

### Color schemes

*Settings › Window Color Scheme* offers Breeze, Breeze Dark and Breeze Classic. The chosen scheme is remembered and applied completely when Dolphin starts, including the alternating rows of the details view.

### Hidden files

Cmd+Shift+. shows and hides hidden files, as in Finder, and Option+. does the same. On Linux the shortcut is Ctrl+H, which would become Cmd+H on the Mac, and macOS keeps Cmd+H for *Hide Dolphin*.

### Windows and the Dock

Dolphin reopens the folders and tabs of the last session when it starts, if the radio button *Folders, tabs, and window state from last time* is selected in *Dolphin › Settings… (Cmd+,) › Interface › Folders & Tabs*. On the Mac, Qt moves *Configure Dolphin…* from the *Settings* menu to the application menu, where it is called *Settings…* (Cmd+,). Right-click the Dock icon and choose *New Window* to open another Dolphin window. *File › New Window* and *Open in New Window* open their windows in the same app as well, so all windows share one Dock icon. Files can be dragged between Dolphin and Finder in both directions; when you drop files into Dolphin, it asks whether to copy, move or link them.

### Privacy prompts

macOS asks once before Dolphin may open folders such as Desktop, Documents or Downloads, or removable and network drives. Because the app is signed ad hoc, macOS treats every new version as a new app and asks again after an update. Granting Dolphin *Full Disk Access* in *System Settings › Privacy & Security* avoids the individual prompts, but it also has to be granted again after an update.

### Trash

Move to Trash (Cmd+Backspace, as in Finder) works, but KDE keeps its own trash inside the macOS Trash, in a folder named `KDE.trash`. Finder shows that folder, but it cannot put the files back to where they came from. macOS lets every app put files into the Trash, but only apps with *Full Disk Access* may look inside it, so Dolphin's *Trash* place stays empty until Dolphin has that access (see *Recommended: Full Disk Access* under [Install](#install)). With it, the trashed files appear there and can be restored. Option+Command+Backspace deletes immediately, after a confirmation.

### Usage statistics

Dolphin on Linux can send anonymous usage statistics to KDE if you allow it under *User Feedback* in its settings. This build removes that page and does not collect anything, because the statistics would reach KDE's server as if they came from an official Dolphin build. Feedback about this build is welcome as [issues](https://github.com/sebastian-lapuschkin-sideprojects/dolphin-on-mac/issues), also via *Help › Report Bug…*.

### Help texts

*Help › What's This?* (Shift+F1) explains the part of the window you click next. Where these texts describe Linux behaviour, this build adapts them to the Mac: the terminal panel, the Places panel, the search bar, the Trash, hidden files and the shortcuts for Cut, Copy and Paste. The adapted passages are in English, also when Dolphin runs in another language.

### About this build

*Help › About Dolphin for macOS* describes this build: its version, the macOS-specific extensions and where to report problems. *About Dolphin* shows the release version of this build, for example `26.08.3-mac.012`, and *Help › Report Bug* leads to this project's issues instead of KDE's bug tracker, which does not cover this build. *About KDE* is unchanged.

## What's missing

Some of what Dolphin does on Linux is not available in this build yet.

- **Compress and extract** from the context menu. This needs Ark, which is not bundled.
- **Git integration** (status icons and commands for repositories). This needs dolphin-plugins, which is not bundled.
- **Tools menu.** *Manage Disk Space Usage* and *Compare Files* start Filelight and Kompare, which are not bundled. *Open Terminal* works; see *Terminal* above.
- **Windows shares (SMB), network discovery, phones (MTP, iPhone) and KDE Connect.** SFTP, FTP, WebDAV and fish are included.
- **Baloo features:** tags, ratings, comments, metadata extracted from documents and media, and tooltips with previews.
- **Administrator mode** for opening folders as root.
- **Devices in the Places panel** include internal APFS containers of the startup disk, which Finder hides.
- **The hidden flag of macOS.** Dolphin hides names that start with a dot, but it shows folders that Finder hides with the flag, such as `~/Library` or `/usr`.

## Known issues

These problems are known and being worked on. Reports with details are very welcome as [issues](https://github.com/sebastian-lapuschkin-sideprojects/dolphin-on-mac/issues).

- **Right-click sometimes stops working.** Now and then a right-click (or a two-finger click on the trackpad) neither selects the item nor opens the context menu, while left clicks and double-clicks still work. Opening another folder and going back out restores it. The cause is not known yet; it is not tied to a particular folder. Revision 3 disabled Dolphin's touch gestures on macOS, which did not fix it. In one case, right-clicks failed in another app at the same time, so the cause may lie outside Dolphin.
- **Double-clicks were ignored once.** In one session, double-clicks neither opened folders nor files, and clicking a file name started renaming it instead. Restarting Dolphin fixed it. It may be related to the right-click problem.
- **The space bar starts the selection mode.** In Dolphin, Space toggles *Select Files and Folders*, where clicks select instead of open. With Finder habits, Space is easy to press by mistake; press Space or Esc again to leave the mode.
- **Privacy prompts after every update.** The app is signed ad hoc, so macOS asks again for access to Desktop, Documents, Downloads and drives after each new version (see *Privacy prompts* above).
- **F11 for the information panel** is taken by macOS for *Show Desktop*; use fn+F11 or the menu.
- **F4 terminal on build machines.** If a KDE Craft tree exists at `~/CraftRoot`, the terminal starts in `/` and does not follow navigation. This only affects Macs that build Dolphin themselves.
- **Crashes with accessibility tools.** Dolphin could crash when macOS accessibility services or tools that use them were active. Revisions 3, 4, 10 and 12 fix the crashes seen so far. In revision 12 it was a timer that announced the current item to accessibility tools after its object had been deleted, which could crash Dolphin again at every start.
- **The Trash place looks empty** unless Dolphin has *Full Disk Access* (see *Trash* above).
- **Several privacy prompts at start,** including one about data from other apps. macOS does not let the app explain that prompt. *Full Disk Access* covers all of them, but because the app is signed ad hoc, it has to be granted again after each update.

## What may come

These may come later. None of them is promised, and the order follows the feedback so far.

- Use of the macOS Trash itself, so Finder can put files back
- Ark for compress and extract, and the Git integration from dolphin-plugins
- Hiding tool entries whose apps are missing (Filelight, Kompare)
- A cleaner Devices list in the Places panel, and the iCloud Drive folder as a place
- Hiding the items that macOS marks as hidden
- A signed and notarized app that opens without a warning

## Build it

1. **Prerequisites:** an Apple Silicon Mac with the Xcode Command Line Tools (full Xcode is not needed), Homebrew Python 3.11 or newer, and about 6 GB of free disk space.
2. **Bootstrap [KDE Craft](https://community.kde.org/Craft).** Craft refuses older Python versions, so use Homebrew's Python explicitly:
   ```bash
   curl -L https://invent.kde.org/packaging/craft/-/raw/master/setup/CraftBootstrap.py -o CraftBootstrap.py
   /opt/homebrew/bin/python3 CraftBootstrap.py --prefix ~/CraftRoot --use-defaults
   ```
3. **Build, package and post-process.** The script runs in bash, because `craftenv.sh` fails when sourced from zsh. It applies both patches, runs `craft konsole`, `craft -i dolphin` and `craft --package dolphin`, builds the Quick Look plugin and the search worker, downloads ripgrep, and calls `scripts/postprocess.sh`:
   ```bash
   scripts/build.sh
   ```
   The result is `build/Dolphin-<version>-mac.<revision>-macOS-arm64.dmg` with a `.sha256` file next to it.
4. **Test:** if a Craft tree exists at `~/CraftRoot`, the F4 terminal starts in `/` and does not follow navigation. Rename the tree (for example to `~/CraftRoot.off`) while testing, and rename it back before the next build, because Craft hardcodes its path.
5. **Faster rebuilds (optional):** `scripts/quickbuild.sh` rebuilds only what changed in Craft's existing Dolphin build directory and swaps Dolphin's own binaries and this repository's plugins into the app from the last full build. It skips Craft's packaging and the DMG, so a change to one source file takes about half a minute instead of about seven minutes. The result is `build/quick/Dolphin.app`, marked as a test build; `--install` also replaces `/Applications/Dolphin.app`. Releases always come from `scripts/build.sh`.
6. **ccache (optional):** `craft ccache` installs ccache, and `UseCCache = True` in `~/CraftRoot/etc/CraftSettings.ini` makes Craft compile through it. Full builds then reuse the object files of unchanged sources, which shortens the compile step of about two minutes. Aleks Krasowski suggested this.

### macOS-specific extensions and replacements

Claude, Anthropic's AI assistant, implemented the following custom extensions and replacements specifically for this macOS build:

- **Quick Look thumbnailer** (`quicklook-thumbnailer/`): a new KIO thumbnail plugin that renders previews through macOS Quick Look for formats without a KDE thumbnailer on macOS.
- **Information panel without Baloo** (`patches/dolphin-macos.patch`): the panel is built on macOS, and a small stand-in replaces Baloo's metadata widget.
- **Text previews by default** (same patch): KDE's text thumbnailer, which highlights code with KSyntaxHighlighting, is enabled unless the user has chosen other plugins.
- **Color scheme at start** (same patch): the saved color scheme is applied before the first window is created.
- **Reload after renaming several files** (same patch): the folder is reloaded, so renamed files do not appear twice.
- **New windows and the Dock menu** (same patch): new windows open in the running app, and the Dock icon offers *New Window*.
- **Touch gestures off on the Mac** (same patch): Dolphin's touch-screen gestures are disabled, because trackpad contacts could trigger them.
- **Crash guard for accessibility** (same patch): checks that keep Dolphin from crashing when the file view gets the focus, a corrected row count for the accessible table, and an announcement timer that stops when its accessibility object is deleted.
- **Finder shortcuts for the Trash** (same patch): Cmd+Backspace moves to the Trash, Option+Cmd+Backspace deletes.
- **Last session restored** (same patch): Dolphin reopens the folders and tabs it showed when it was closed. The window appears only after the restore, and the tabs get their icons when it is shown.
- **No KFind button** (same patch): the search options no longer offer to install KFind, which does not exist for macOS.
- **Folder colors at once** (same patch): after *Set Folder Icon* or a folder color, the open Dolphin windows reload, because the change notice that KDE sends over D-Bus never arrives on macOS.
- **Filled folder icons** (same patch): folders in the details view and in the tabs use the filled Breeze folders also below 32 points.
- **Settings… in the application menu** (same patch): Qt calls the entry *Preferences…*, which macOS replaced with *Settings…* only when Dolphin was started from the Dock or Finder. For English, the entry is now always *Settings…*.
- **Settings dialog** (same patch): no *User Feedback* page and no usage statistics, a corrected note on the *Trash* page, and an icon for the *Interface* page.
- **Copy and paste in the terminal** (same patch): Cmd+C and Cmd+V copy and paste in the F4 terminal instead of reaching the shell.
- **Help texts for the Mac** (same patch): the *What's This* texts that describe Linux behaviour are adapted.
- **About this build** (same patch): *Help › About Dolphin for macOS*, the release version in *About Dolphin*, and bug reports to this project.
- **Folder preview in the information panel** (`patches/dolphin-macos.patch`): the panel's preview of a hovered folder steps through its contents, with a setting on the *Panels* page and in the panel's context menu.
- **Thumbnail worker** (`thumbnail-worker/`): KDE's thumbnail worker from kio-extras 26.08.3, rebuilt with one change, so that folder previews work.
- **Deleted files leave the search results** (`patches/dolphin-macos.patch`): files moved to the Trash or deleted from search results disappear from the results.
- **Search worker** (`filenamesearch-worker/`): KDE's `filenamesearch` worker from kio-extras, built for macOS. Its helper script searches file contents with the bundled ripgrep and merges the results with Spotlight's.
- **Open Terminal with Terminal.app** (same patch): *Open Terminal* and *Open Terminal Here* open a Terminal window in the folder instead of trying to start Konsole.
- **Konsole bundling** (`patches/craft-blueprint-dolphin.patch`): Konsole is added as a runtime dependency, so the F4 terminal works.
- **Bundle fixes** (`scripts/postprocess.sh`): the kioworker location, the Info.plist metadata, the ad-hoc signature and the DMG packaging.

Contributions from others:

- **Finder's shortcut for hidden files** (`patches/dolphin-macos.patch`): Cmd+Shift+. and Option+. show and hide hidden files, contributed by Aleks Krasowski in [pull request #1](https://github.com/sebastian-lapuschkin-sideprojects/dolphin-on-mac/pull/1).

### Choices and why

- **KDE Craft as the build system.** Craft is KDE's official cross-platform build tool, and KDE publishes a macOS arm64 binary cache for it. Only Dolphin, Konsole and a few Qt modules are compiled locally, so a build takes minutes instead of hours. The KDE Homebrew tap stops at Dolphin 23.08 on KF5, and MacPorts has no KF6.
- **Konsole as an extra dependency.** Dolphin's terminal panel is compiled in on macOS (`HAVE_TERMINAL`), but it needs `konsolepart` at runtime. `patches/craft-blueprint-dolphin.patch` makes Konsole a runtime dependency of Dolphin, so Craft bundles it. Konsole is not in the macOS binary cache and is built from source.
- **Information panel without Baloo.** Upstream builds the information panel only with Baloo, which supports Linux and FreeBSD only. `patches/dolphin-macos.patch` builds the panel on macOS anyway and replaces Baloo's metadata widget with a small stand-in that shows basic file information.
- **Text previews enabled by default.** KIO excludes its text thumbnailer from the default plugin list. The patch adds it to Dolphin's defaults on macOS, because it renders the first page of text and source files with syntax highlighting. Users can still switch it off in the preview settings.
- **Color scheme applied before the first window.** Upstream applies the saved color scheme only while the main window is being built, so some views keep the default palette until the scheme is changed by hand. The patch applies it right after the application starts and uses a single color scheme manager instead of two.
- **Reload after renaming several files.** On Linux, KIO announces renames to all open views over D-Bus (KDirNotify), which is not available in this build. After a batch rename, the folder watcher then adds the new names while the old entries stay, so every file appears twice until the folder is opened again. On macOS the patch reloads the folder once the batch rename has finished and keeps the renamed files selected.
- **New windows in the running app.** Upstream opens a new window by starting a second `dolphin` process. On macOS that program is not on the search path, and a second process would get a Dock icon of its own. The patch opens new windows in the running app instead and adds *New Window* to the Dock menu.
- **Touch gestures off on the Mac.** Dolphin's file view has gestures for touch screens; a two-finger tap, for example, toggles the selection like Ctrl+click. Qt can report trackpad contacts as touch input, so on a Mac the two-finger click for the context menu could also trigger that gesture, and the view sometimes stopped reacting to double-clicks or right-clicks until a restart. Macs have no touch screens, so the patch disables these gestures on macOS. This is the most likely cause of those reports, but it is not proven yet.
- **Filled folder icons.** Breeze draws folders at 16, 22 and 24 pixels as monochrome outlines and uses its filled folders only from 32 pixels on. On a Retina display a 16-point icon has 32 pixels and is filled, on other displays it is an outline, so the details view and the tabs looked different depending on the screen. The patch renders folder icons below 32 points from the filled artwork at every scale; other icons are unchanged.
- **Crash guard for accessibility.** When the file view gets the focus, Dolphin asks for the view's accessibility object and used it without checks; on macOS this crashed twice in testing. The patch checks that the view still exists and that the object has the expected type.
- **Cmd+C and Cmd+V in the terminal.** On macOS, Qt maps the Command key to Ctrl, so Konsole's copy and paste shortcuts become Cmd+C and Cmd+V, the same keys as Dolphin's copy and paste for files. On top of that, the embedded Konsole part claims every key with a single modifier for the shell. The patch catches both keys while the terminal has the focus and runs Konsole's own copy or paste action, so neither the shell nor Dolphin's file actions receive them.
- **Thumbnail worker rebuilt.** KDE's thumbnail worker draws a folder preview on top of the folder icon, which it looks up in the icon theme. On Linux the theme belongs to the system; on macOS only the app bundles Breeze, and the worker, a separate process, did not load it. The folder icon came back empty, so every folder preview failed, including the previews shown while hovering. The rebuilt worker sets up the icon theme as Dolphin does; everything else is the unchanged kio-extras source, and the thumbnail plugins are those of the Craft package.
- **Folder preview in the information panel.** In KDE's Dolphin, the folder icon in the view flips through a folder's contents while the mouse rests on it, and the big preview in the information panel just sits next to it and watches. That seemed a waste of a perfectly good large preview. This build lets the panel flip along, through the same pages at the same pace (`HoverSequenceInterval`, one second by default here, 700 ms in KDE), only for a hovered folder and only while the panel is visible; pages it has already made are reused. Why? Because it is the obvious thing to do, and it looks nice! If you prefer your panel calm, the setting `folderPreviewSequence` (on by default) puts it back to sleep.
- **Deleted files in search results.** On Linux, KIO announces deleted files over D-Bus and every view removes them. Folder views on macOS still update because KDirWatch watches the folder, but search results are not watched, so a deleted file stayed in the results until the next search (issue #2). After *Move to Trash* or *Delete*, the patch removes files that no longer exist from views that do not show a local folder; folder views keep relying on KDirWatch.
- **Search worker built separately.** kio-extras does not build `filenamesearch` on Apple platforms. On macOS the worker uses D-Bus only to load an optional KDE service, and that call fails quietly, so the unchanged worker builds as a standalone plugin. Its helper script searches file contents with `rga` or `rg`, which are rarely installed on a Mac, so this build brings its own ripgrep (see below).
- **ripgrep bundled, merged with Spotlight.** The search by name never needed an index, but the search in file contents did: without ripgrep, it could only fall back to Spotlight, which misses folders it has not indexed. The build therefore downloads the official arm64 release of ripgrep (pinned by version and SHA-256 in `scripts/build.sh`, about 4 MB, only system libraries) and places it in `Contents/MacOS`. ripgrep reads plain text only, so the helper script also asks Spotlight (`mdfind -onlyin`), which knows PDF, Office and iWork documents. Spotlight goes first, because it answers at once from its index, while ripgrep may need minutes for a large folder tree; a revision that ran ripgrep first showed nothing for a long time. Duplicates are removed while each result is passed on at once, and ripgrep uses all cores on the Mac. A search *Everywhere* skips `/System` and `/Volumes`, which would otherwise make ripgrep go through the startup disk twice.
- **Open Terminal with Terminal.app.** Dolphin's *Open Terminal* starts the KDE terminal application, which this build does not bundle (Konsole is only included as the F4 panel). On macOS the patch runs `open -a Terminal <folder>`, which opens a new Terminal window in that folder.
- **Bug reports to this project, About KDE unchanged.** Problems in this build may come from the macOS patches, which KDE does not maintain, so *Report Bug* points to this repository, and a separate *About Dolphin for macOS* entry describes the build. *About KDE* describes the KDE community and stays as it is, and *About Dolphin* keeps its authors and only gains the release version and a pointer to the new entry.
- **Last session without D-Bus.** Dolphin saves its folders and tabs when it closes, but restores them only if it finds itself as the single running instance on the D-Bus session bus. macOS has no session bus, so the count was always zero and the saved state was never used. On macOS one Dolphin process holds all windows, so the patch restores the state whenever the setting asks for it. The window is shown only after the restore, which avoids a flicker at start; tab icons, which Dolphin loads only while the tab bar is visible, are loaded when it appears.
- **kioworker in `Contents/MacOS`.** KIO looks for `kioworker` there, but Craft installs it to `Contents/MacOS/kf6`. Without the copy, KIO falls back to in-process workers and thumbnails break.
- **Info.plist metadata.** Craft leaves the bundle identifier, name and version empty. They are set to `org.kde.dolphin`, `Dolphin` and the release version, and the texts for the macOS privacy prompts are added.
- **Quick Look instead of more KDE thumbnailers.** KDE's PDF and RAW thumbnailers (kdegraphics-thumbnailers) have no Craft blueprint. A small KIO plugin that asks macOS Quick Look covers these formats and more, and it shows the same previews as Finder on each Mac.
- **Plugin location `Contents/MacOS/kf6/thumbcreator`.** KIO assigns each MIME type to the first plugin it finds, and this folder is searched before `Contents/PlugIns`. That lets the Quick Look plugin win over `opendocumentthumbnail` for Microsoft Office files, because that plugin only reads embedded thumbnails, which most Office files lack. 3MF is left to `opendocumentthumbnail`, because Quick Look has no 3MF thumbnails.
- **Signing.** The bundle is signed ad hoc after post-processing. A Developer ID and notarization would remove the Gatekeeper step but require a paid Apple developer account.
- **Compression.** The DMG uses ULMO (LZMA), which is about 20 % smaller than the default UDZO.
- **Version numbers.** This build forks a given Dolphin release and adds to it, so a release is numbered as the Dolphin version plus a revision of this build with three digits, for example `26.08.3-mac.012`. The revision is kept in `MAC_REVISION`, counts up with every macOS build of the same Dolphin version and starts again at 1 with a new one. The three digits keep the releases in order on GitHub, which sorts release tags alphabetically; the releases up to `mac.011` were renamed accordingly, and the apps built before show their version without the leading zeros (for example `26.08.3-mac.11`). Inside the bundle, the short version is the Dolphin version (`26.08.3`) and the build version adds the revision without leading zeros (`26.08.3.12`). Each release also carries the DMG as `Dolphin-macOS-arm64.dmg`, so the download link stays the same.

### Repository layout

- `MAC_REVISION`: the revision of this build on top of the Dolphin version.
- `scripts/build.sh`: the end-to-end build after the Craft bootstrap.
- `scripts/quickbuild.sh`: fast test builds on top of the last full build (incremental compile, binaries swapped into the app, no DMG).
- `scripts/postprocess.sh`: turns Craft's DMG into the shareable DMG (kioworker, Info.plist, Quick Look plugin, search worker, thumbnail worker, ripgrep, signing, ULMO).
- `patches/craft-blueprint-dolphin.patch`: adds Konsole as a runtime dependency to Craft's Dolphin blueprint and registers the source patch.
- `patches/dolphin-macos.patch`: changes to the Dolphin sources (information panel without Baloo, text previews by default, early color scheme, reload after batch rename, new windows and the Dock menu, touch gestures, accessibility checks, copy and paste in the terminal, help texts, the About dialog for this build).
- `quicklook-thumbnailer/`: the KIO thumbnail plugin (C++ and Objective-C++, KF6).
- `filenamesearch-worker/`: KDE's search worker from kio-extras 26.08.3 with a standalone CMake file, and its helper script (bundled ripgrep plus Spotlight).
- `thumbnail-worker/`: KDE's thumbnail worker from kio-extras 26.08.3 with a standalone CMake file; the only change, in `thumbnail.cpp`, is marked `dolphin-on-mac`.

## Licence

- Dolphin for macOS is free software under the [GNU General Public License](LICENSE), version 3 or later, except for the download button.
- The download button `assets/download-dolphin.png` is derived from Dolphin's app icon (© 2016 Alessandro Longo, 2025 Darshan Phaldesai) and keeps its license, LGPL-3.0-only or a later LGPL version accepted by KDE e.V.
- The app you download carries Dolphin, Konsole, the KDE Frameworks, Qt, FFmpeg, ripgrep and other software under their own licences (mostly GPL and LGPL; ripgrep is under the MIT licence or the Unlicense, with its licence files in `Contents/Resources/ripgrep`). Their source code is available from [invent.kde.org](https://invent.kde.org), [download.kde.org](https://download.kde.org) and the respective upstream projects. Craft keeps the exact source archives it used in `~/CraftRoot/download/archives`.
- KDE, Plasma and Dolphin are trademarks of KDE e.V. Mac, macOS, Finder and Quick Look are trademarks of Apple Inc.
