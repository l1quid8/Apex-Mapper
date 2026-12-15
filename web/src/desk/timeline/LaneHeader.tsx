// The fixed left-column header for one animated parameter row: expand caret,
// name, current value, keyframe navigation and remove. Presentational only.
import {
  ChevronLeft,
  ChevronRight,
  ChevronDown,
  Diamond,
  X,
} from "lucide-react";
import { metrics, type LaneHeaderProps } from "../contracts";
import "./lane-header.css";

export function LaneHeader({
  label,
  readout,
  expanded,
  selected,
  keyed,
  onToggleExpand,
  onToggleKey,
  onPrevKey,
  onNextKey,
  onRemove,
  onSelect,
}: LaneHeaderProps) {
  return (
    <div
      role="group"
      aria-label={label}
      className="dkLaneHeader"
      data-selected={selected}
      data-expanded={expanded}
      style={{ width: metrics.header, height: metrics.lane }}
      onClick={(e) => {
        if (e.target === e.currentTarget) onSelect();
      }}
    >
      <button
        type="button"
        className="dkLaneBtn dkLaneCaret"
        aria-label={"Expand " + label}
        aria-expanded={expanded}
        title={expanded ? "Hide curve" : "Show curve"}
        onClick={onToggleExpand}
      >
        {expanded ? <ChevronDown /> : <ChevronRight />}
      </button>
      <button
        type="button"
        className="dkLaneName"
        aria-pressed={selected}
        title={label}
        onClick={onSelect}
      >
        {label}
      </button>
      <output className="dkLaneReadout" aria-live="off" title={readout}>
        {readout}
      </output>
      <button
        type="button"
        className="dkLaneBtn"
        aria-label={"Previous " + label + " keyframe"}
        title="Previous keyframe"
        onClick={onPrevKey}
      >
        <ChevronLeft />
      </button>
      <button
        type="button"
        className="dkLaneBtn dkLaneKeyToggle"
        aria-label={label + " keyframe at playhead"}
        aria-pressed={keyed}
        title={keyed ? "Remove keyframe" : "Add keyframe"}
        onClick={onToggleKey}
      >
        <Diamond />
      </button>
      <button
        type="button"
        className="dkLaneBtn"
        aria-label={"Next " + label + " keyframe"}
        title="Next keyframe"
        onClick={onNextKey}
      >
        <ChevronRight />
      </button>
      <button
        type="button"
        className="dkLaneBtn dkLaneRemove"
        aria-label={"Remove " + label + " animation"}
        title="Remove animation"
        onClick={onRemove}
      >
        <X />
      </button>
    </div>
  );
}
