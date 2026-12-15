# Free tier and one-time unlock

Issue #33. One non-consumable in-app purchase (`com.apexmapper.ios.unlock`, Family Sharing on) removes every
limit. There's no subscription, no ads and no feature locked behind it. The free tier has two limits, and
nothing else differs.

| Limit | Free | Unlocked |
|---|---|---|
| Shapes per project | 4 (`FreeTier.shapeCap`) | No limit |
| Clean projection | 10 minutes (`outputAllowance`), then the watermark stays on for 24 hours (`lockDuration`) | No watermark |

Opening, editing, playing, exporting, importing media and calibrating are always free. The price is set in App
Store Connect. The only paywall numbers in code are in `FreeTier` (Swift) and `FREE_TIER` (web).

## Rules

1. **Shape cap.** A project holds `mapping.warpViews`, hidden shapes included. Every path that adds shapes asks
   `ShapeGate` first, through `ProjectStore.requestShapeCapacity(_:)` on iOS or `Studio.requestShapeCapacity`
   on web. If the result would be over 4, nothing is added and the paywall opens (`.shapeCap`). Undo and redo
   only restore states that already existed, so they aren't gated.
2. **Over-cap projects still open.** A file with more than 4 shapes (from a friend, from web or edited by hand)
   imports, edits and plays. While free, its projector output carries the watermark from the first frame, and
   the paywall explains this once after import (`.overCapProject`). The watermark on output is what enforces
   the cap. The create-path gate just tells people about it sooner.
3. **Output meter.** Free projection is counted in seconds of content reaching a viewer beyond the phone
   ("What counts as projecting" below). At 600 seconds the lock starts and the watermark goes on for 24 hours.
   When the lock ends, the allowance is back to 600. The meter belongs to the device, not the project, so
   duplicating or switching projects changes nothing.
4. **Watermark.** The Apex Mapper mark is drawn inside every mapped shape's own UV space at 70% strength and
   24% of the shape's shorter side. It drifts on a slow path (`WatermarkStyle.driftCenter`) within
   0.22–0.78 of each shape. It warps onto the wall with the content, so it can't be cropped off, aimed off the
   building or taped over without covering the show too. It appears only on the projector feed and, when the
   phone screen itself is being captured, on editor previews. Thumbnails and exported files never have it.
5. **Calibration is free.** In Map mode a free projector shows only the calibration pattern over black, and
   that isn't metered. Paid users still see their content under the pattern.
6. **No cached entitlement.** StoreKit 2 keeps verified transactions on the device and answers offline. The
   app reads `Transaction.currentEntitlements` at launch and listens to `Transaction.updates`. It accepts only
   `.verified` transactions with no `revocationDate`, so a refund locks again. Until StoreKit answers
   (`pending`, at most 3 seconds) there is no watermark and the meter doesn't run. The shape gate treats
   `pending` as free, and the paywall sheet closes itself when the unlock arrives.

## What counts as projecting

The meter runs while all of these are true:

- the entitlement is `free`
- the app isn't in the background (Control Center and other overlays don't stop the show, so they don't stop
  the meter)
- either a projector scene is connected and showing slot content (no test pattern, not the free Map-mode
  calibration view), or no projector scene is connected and the main screen is being captured (AirPlay
  mirroring, screen recording, a capture card: `UITraitCollection.sceneCaptureState == .active`)

Seconds are counted from a monotonic clock and capped at 2 seconds per tick, so changing the wall clock or
pausing in the debugger never adds or removes usage.

## Anti-gaming

| Attempt | What stops it |
|---|---|
| Add shapes past 4 by any button, duplicate, template, paste or preset | One gate (`ShapeGate`) on every create path |
| Import a bigger project (from web, a friend or a hand-edited file) | Over-cap projects are watermarked on output |
| Duplicate the project or start a new one to reset the timer | The meter belongs to the device |
| Stop at 9:59 and start again | Usage adds up and resets only when a lock ends |
| Force-quit just before 10:00 | Usage is written 5 s ahead (`precharge`). A used-up allowance with no lock locks at the next launch |
| Delete and reinstall the app | The meter lives in the Keychain, which survives deleting the app |
| Change the clock without rebooting | A lock is timed by uptime, which the clock doesn't affect |
| Reboot and wind the clock back | Wall clock behind the high-water mark: the lock restarts (`tamperEvents`) |
| Mirror or record the phone screen instead of using a projector scene | Captured screen counts as output and previews get the watermark |
| Stay in Map mode with the pattern faded out | Free Map mode shows no content on the projector |
| Crop, mask or aim the projector away from the logo | The logo is inside every shape and moves |
| Pretend to be unlocked by editing settings | Nothing is cached. Only verified StoreKit transactions unlock |
| Refund after buying | `revocationDate` locks again |

**The one hole left.** An app with no server can't know the real time after a reboot. Someone who reboots,
sets the clock a day ahead *before* opening the app, and leaves it there gets one extra 10 minutes. Doing it
again means rebooting and moving the clock another day ahead each time, with the phone's clock wrong the
whole time. When they put the clock right, the next lock restarts in full. The scenario named "known offline
hole" pins this, so any change to it is deliberate. Closing it would need a network time check, and this app
makes no network calls of its own.

Also out of scope: jailbroken devices and patched binaries.

## Web (Aperture)

Web follows the same rules with the same numbers (`web/src/paywall.ts`, which passes the same
`docs/paywall/meter-scenarios.json`). It's an offline prototype with no payments. The Workbench has a
"Pretend unlocked" switch and meter debug buttons. Its meter is kept in `localStorage`
(`apex.paywall.meter.v1`) and shared by every study variant. Each page load counts as a boot, so the meter
there is only as strong as `localStorage`, which is fine for a prototype. The watermark is drawn on the
simulated projector canvas only.

## Testing on iOS

- The `ApexMapper` scheme's Run action uses `ApexMapper/Resources/ApexMapper.storekit`, so purchase, Ask to
  Buy, refund and restore all work in the simulator with no App Store Connect setup.
- DEBUG builds add a Paywall section to Settings: reset the meter, set usage to 9:50, end the lock and show
  the current state.
- Before release: create the non-consumable `com.apexmapper.ios.unlock` in App Store Connect with Family
  Sharing on, set the price, and attach it to the version.
