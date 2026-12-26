# Changelog

All notable changes to this project are documented in this file.

## 2.2.0 - Unreleased

This release updates compatibility for patch 12.2.0, saves your forced tank per character, and brings a redesigned settings window that stays up to date while it is open.

### Added
- The settings window now shows who your macro points at in large text, with a tag for Auto, Forced, or Off.
- Every option in the settings window now has a tooltip.

### Changed
- Redesigned the settings window: options are grouped under headings, and Auto, the detected tanks, and My target sit in one row.
- Renamed Disable Delve Functionality to Delve support, which is on by default. Your saved choice is kept.
- Auto replaces Clear, Done replaces OK, and Set or Enter applies a typed name without closing the window.
- My target no longer needs a friendly unit targeted when you click it.
- Updated addon interface metadata for patches 12.2.0 and 12.1.7.
- The settings window now shows Delve redirect targets: inspected tanks, your pet, or the Delve companion.
- The settings window now updates while it is open, including the tank list, profile line, and Enable Addon checkbox.
- The forced tank is now saved per character. An existing forced tank moves to the first Rogue or Hunter that logs in.
- Slash commands now accept capital letters, and a mistyped command shows the help.
- Group changes that happen close together now share one macro refresh, and other players' pets no longer trigger one.
- Shared tank detection, class colors, and profile names between the macro and the settings window.

### Fixed
- Fixed Delve chat announcements, which never appeared. Your target is now announced once each time you enter a Delve.
- Announcements now wait for a target, so a tank or companion who joins a moment later is still announced.

### Removed
- Removed unused files, unused styling code, and checks that could never apply.

## 2.1.1 - 2026-10-13

This release updates compatibility for patch 12.1.5 and modernizes the settings dialog.

### Changed
- Updated addon interface metadata for patch 12.1.5.
- Restyled the settings dialog with a flat dark panel, accent title bar, and flat buttons.
- Bumped addon version references to `2.1.1`.

### Fixed
- Fixed settings dialog dividers overlapping the checkboxes.

## 2.1.0 - 2026-08-11

This release updates compatibility for patch 12.1.0 and adds a default-off Delve functionality toggle.

### Added
- Added a new settings checkbox, Disable Delve Functionality, defaulting to off, to disable Delve-specific behavior.
- Added `/dirtytricks delve [on|off]` slash command support to toggle Delve functionality without opening settings.

### Changed
- Updated addon interface metadata for patch 12.1.0.
- Bumped addon version references to `2.1.0` across metadata and documentation.

## 2.0.12 - 2026-05-11

This release fixes Hunter Misdirection target priority in grouped content so detected tanks are preferred over pets in 5-player parties and Mythic+ runs.

### Fixed
- Fixed Hunter Misdirection macro target ordering so grouped tank targets are used before pet targeting when a valid tank is detected.
- Kept solo Hunter behavior unchanged, where Misdirection still prefers pet targeting.

## 2.0.11 - 2026-04-21

This release updates addon compatibility for patch 12.0.5 and adds spacing between the quick-select tank buttons and manual tank override field in the settings dialog.

### Changed
- Updated addon interface metadata for patch 12.0.5 and bumped visible version references to `2.0.11`.

### Fixed
- Fixed settings dialog spacing so the quick-select tank buttons no longer crowd the manual tank selection field in party and raid groups.

## 2.0.10 - 2026-03-31

This hotfix republishes the addon with updated package contents so CurseForge receives the latest files.

### Fixed
- Repackaged release artifacts from the current commit to ensure updated TOC and versioned files are included on CurseForge.

## 2.0.9 - 2026-03-31

This release updates addon metadata for current client compatibility.

### Fixed
- Fixed TOC interface metadata to resolve outdated addon interface warnings.

### Changed
- Bumped addon version metadata and documentation references from `2.0.8` to `2.0.9`.

## 2.0.8 - 2026-03-31

This release adds a chat announcement toggle, reduces notification spam to context-change transitions only, recognises Delve as its own group context, stops Delve inspect scanning once a tank is confirmed, and polishes the settings dialog.

### Added
- Added `NotifyPrint` helper in Core and Settings modules so all automatic chat output is routed through the announcements toggle.
- Added `HasConfirmedDelveTank` check that stops Delve inspect scanning early once a tank spec is confirmed, avoiding unnecessary inspect requests.
- Added Delve-specific announcement contexts (`delve-solo`, `delve-party`) so entering or leaving a Delve fires its own context-change notification.

### Changed
- Changed chat announcements toggle (Settings → Enable Chat Announcements) to suppress all automatic addon output including macro creation, macro update, and tank-selection messages; slash command and debug output is always shown regardless of the toggle.
- Changed notifications to fire only once per group context transition (solo / party / delve / raid) instead of repeating on every macro update cycle.
- Changed Delve inspect scans to use a single-flight queue so only one party member inspect can be pending at a time.
- Changed Delve session handling to keep inspect cache for still-present party members during transient Delve roster and zone events.
- Changed settings dialog size from 420×340 to 440×360 with refreshed border and title bar colours and brighter section dividers.

### Fixed
- Fixed Delve inspect churn that could trigger extra inspect requests for multiple tank-capable party members.
- Fixed Delve inspect stalls by adding bounded timeout recovery with a single retry before marking the member complete for the session.

### Added (prior)
- Added extended `/dirtytricks debug` visibility for Delve inspect session, retry, and last-target state.

## 2.0.7 - 2026-03-27

This release hardens Delve inspect behavior so it cannot interfere with normal inspect usage outside Delves.

### Changed
- Scoped Delve inspect state handling so scans reset immediately when Delve conditions are no longer active.
- Restricted inspect-ready processing to addon-initiated Delve inspect requests only.

### Fixed
- Fixed inspect leakage that could interrupt manual player inspection outside Delves.

### Added
- Added `/dirtytricks debug` counters for pending and cached Delve inspect state visibility.

## 2.0.6 - 2026-03-20

This release improves Delve tank detection for groups where role assignments are unavailable.

### Added
- Added Delve inspect scan support for party members in tank-capable classes.
- Added inspected specialization cache handling for asynchronous tank detection updates.

### Changed
- Changed Delve scan behavior to only run inspect logic when at least one real player (besides the user) is in the party.
- Updated grouped Delve profile label output from `Party` to `Delve`.

### Fixed
- Fixed Delve grouped detection where role-based APIs return no assigned tank roles.

## 2.0.5 - 2026-03-19

This release improves raid/party stability, reduces chat spam, and adds better raid targeting controls.

### Added
- Added a default-off raid option to prefer tanks in the same odd/even raid subgroup parity as the player.
- Added ready check triggered macro refresh support for near-immediate target updates before pull.
- Added extended `/dirtytricks debug` output for raid subgroup parity and final tank ordering visibility.

### Changed
- Changed automatic chat notifications to fire once per context transition (`solo`, `party`, `raid`) instead of repeatedly during roster churn.
- Added a short raid settle window before automatic macro refresh to reduce target thrash while raid groups are reorganizing.
- Updated tank selection ordering to keep settings panel and runtime detection behavior aligned.

### Fixed
- Fixed settings tank list class coloring so each detected tank name uses its own class color.

## 2.0.4 - 2026-03-18

This release establishes a clean forward tag flow after the earlier 2.0.3 tag mismatch.

### Changed
- Bumped addon metadata and documentation version references from 2.0.3 to 2.0.4.

### Release
- Created a new release line for clean semantic version and tag progression.

## 2.0.3 - 2026-03-18

This release improves target detection reliability and startup behavior.

### Changed
- Improved group tank detection behavior in mixed and raid-role edge cases.
- Added throttling for automatic tank-change announcements during rapid roster updates.

### Fixed
- Settings dialog initialization now only runs for this addon's ADDON_LOADED event.
- Prevented duplicate settings dialog creation on load.

## 2.0.2 - 2026-03-12

Release pipeline fix release.

### Fixed
- Removed dependency on CurseForge SVN externals during packaging to prevent release failures.
- Updated release workflow configuration for current GitHub Actions runtime compatibility.
- Corrected CurseForge project mapping in package metadata.

## 2.0.1 - 2026-03-12

This is a re-release focused on reliability and polish.

### Changed
- Updated slash command usage from `/sar` to `/dirtytricks`.
- Tuned detection logic for more reliable redirect target selection.
- Improved settings layout by moving version text to the bottom and adding a top-right close button.

### Fixed
- Resolved bundled library packaging issues for a cleaner CurseForge release.
- Minor menu and settings UI behavior fixes.

## 1.1.4 - 2026-03-01

### Added
- ElvUI-aware visual styling fallback support for the settings dialog.

### Improved
- General stability and update flow improvements for macro refresh behavior.
