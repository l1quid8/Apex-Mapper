import { Diamond } from "lucide-react";
import type { Dial, Spec } from "./catalog";
import type { Clip, Slot } from "./document";
import type { Studio } from "./store";
import {
  fxLaneFor,
  laneFor,
  resolve,
  total,
  uid,
  type Param,
} from "./timeline";

type Target = { slot: Slot } & (
  { kind: "param"; param: Param } | { kind: "fx"; effect: Spec; dial: Dial }
);

export function AnimateButton({
  app,
  target,
  label,
}: {
  app: Studio;
  target: Target;
  label: string;
}) {
  const { clips, activeSceneID } = app.doc.play.show;
  const hit = resolve(clips, app.playheadTicks);
  // A scene may occur several times. Keep the current occurrence when possible.
  const clip =
    hit?.clip.sceneID === activeSceneID
      ? hit.clip
      : clips.find((c) => c.sceneID === activeSceneID);
  const { slot } = target;
  const existing =
    target.kind === "param"
      ? clip?.apexParamLanes.find(
          (l) => l.slotID === slot.slotID && l.param === target.param,
        )
      : clip?.apexFXLanes?.find(
          (l) =>
            l.slotID === slot.slotID &&
            l.effect === target.effect.kind &&
            l.key === target.dial.key,
        );
  function animate() {
    const destination: Clip = clip ?? {
      id: uid(),
      sceneID: activeSceneID,
      durationTicks: 1800,
      sourceStartTicks: 0,
      apexParamLanes: [],
    };
    let id = existing?.id;
    if (!existing)
      app.edit(
        "Animate " + label,
        () => {
          if (!clip) clips.push(destination);
          if (target.kind === "param") {
            const lane = laneFor(slot, target.param);
            destination.apexParamLanes.push(lane);
            id = lane.id;
          } else {
            const lane = fxLaneFor(slot, target.effect, target.dial);
            (destination.apexFXLanes ??= []).push(lane);
            id = lane.id;
          }
        },
        true,
      );
    if (destination !== hit?.clip)
      app.playheadTicks = total(clips.slice(0, clips.indexOf(destination)));
    const panel = app.panel;
    app.switchMode("Show");
    app.targetLane = id!;
    if (panel === "Tune" || panel === "FX") app.open(panel);
    app.refresh();
  }
  return (
    <button
      type="button"
      className="dtAnimate"
      aria-pressed={!!existing}
      aria-label={"Animate " + label}
      title={"Animate " + label}
      onClick={animate}
    >
      <Diamond fill={existing ? "currentColor" : "none"} />
    </button>
  );
}
