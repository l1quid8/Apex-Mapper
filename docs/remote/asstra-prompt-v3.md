# Prompt for Asstra — critique the V3 remote mockup

Open `docs/remote/mockups-v3.html` and look at it. Serve it with `python3 -m http.server` from `docs/remote` if you want it rendered; screenshots already exist as `v3ph0..4.png` and `v3desk.png`.

This is mockup **V3** for issue #44 — controlling Apex Mapper on a desk machine from the iPhone app. Two earlier passes exist (`mockups.html`, `mockups-v2.html`). V3 supersedes both.

## What Tyler has already decided

1. **One control set, two targets.** The phone app is not forked. A dropdown sits in the top bar where the project name sits. It lists **This iPhone**, then paired machines by name with their round-trip time, then **+ Pair a machine**. Picking a desk changes routing only — Map / Play / Show, sub-tabs, corner picker, nudge keys are byte-identical between local and remote. Views never branch on "remote".
2. **No tether banner.** The machine name and ping live inside the chip itself. Local is grey and silent. Remote turns that one chip cyan.
3. **The QR is a setting, not a dialog.** Phone: Prism (top-left) → Project vault → **Phones**, directly under Preferences. Desk: a **Phones** field in the Project dock. The top-bar popover is an alert layer only — who is asking, who is driving, a link to that setting.
4. Approval always happens on the desk. A scan only asks. Codes are one-use and expire in two minutes.

## What to check, in this order

- **Token fidelity.** Colours must come from `web/src/style.css` and `ApexTheme.Palette` — volt `#D8FF3E` with dark ink `#111609`, cyan only for tether/patched surfaces, red only for live. Flag anything invented.
- **Top-bar fidelity.** Compare with the real phone top bar and the real desk bar. Glass pill left holding the vault button and the name/target, glass pill right holding the output readout. Real dock tab names, real status bar. Flag any control the real app does not have.
- **Target chip.** Is one chip enough signal for remote, or is something missing that a person actually needs mid-show? Argue it, do not just approve.
- **The Phones sheet.** Read the codebase for how Preferences and the Project dock actually lay out. Is this the right home? Is anything in the sheet ambiguous about what approval does?
- **Sizing.** Nothing under 36 px on the phone, dialog content must fit the 380 px stage without scrolling, 18 px radius on dialogs.
- **Failure states.** Wi-Fi drop mid-show, desk sleep, two phones at once, a revoke while a gesture is in flight. Does the mockup imply an answer, or dodge it?

## Output

A numbered critique with the screen name on each item. For every item: what is wrong, what to change, and how confident you are. Rank by what would bite a real operator first. No code, no rewrite of the file — critique only. Say plainly if a decision above is wrong, do not rubber-stamp it.
