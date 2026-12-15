import { Diamond } from "lucide-react";
import type { Slot } from "./document";
import type { Studio } from "./store";
import type { LaneTarget } from "./desk/contracts";
import { animated, findLane, keyAt, sceneClip, toggleKey } from "./desk/keys";

/**
 * The keyframe diamond beside a slider. Pressed when a keyframe sits under
 * the playhead; `data-animated` when the parameter has a lane. Clicking adds
 * or removes the keyframe at the playhead without leaving the workspace.
 */
export function AnimateButton({
  app,
  slot,
  target,
  label,
}: {
  app: Studio;
  slot: Slot;
  target: LaneTarget;
  label: string;
}) {
  const clip = sceneClip(app);
  const lane = clip && findLane(clip, target);
  const at = animated(app, target);
  const keyed = !!at && !!keyAt(at.lane, at.time);
  return (
    <button
      type="button"
      className="dtAnimate"
      aria-pressed={keyed}
      data-animated={lane ? "true" : "false"}
      aria-label={"Animate " + label}
      title={
        (keyed ? "Remove keyframe · " : lane ? "Add keyframe · " : "Animate ") +
        label
      }
      onClick={() => toggleKey(app, slot, target, label)}
    >
      <Diamond
        fill={keyed || lane ? "currentColor" : "none"}
        fillOpacity={keyed ? 1 : 0.35}
      />
    </button>
  );
}
