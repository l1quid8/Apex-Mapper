import type { Dial, Spec } from "./catalog";
import type { Slot } from "./document";
import type { Param } from "./timeline";

/** Placeholder: the real component (owned by the timeline work) replaces this file. */
export type AnimateTarget =
  | { kind: "param"; slot: Slot; param: Param }
  | { kind: "fx"; slot: Slot; effect: Spec; dial: Dial };

export function AnimateButton(props: { target: AnimateTarget; label?: string }) {
  return (
    <button type="button" className="dtAnimate" aria-label={"Animate " + (props.label ?? "")} />
  );
}
