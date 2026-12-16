// Timeline zoom controls: zoom out, a log-scale slider, zoom in and Fit.
import { ZoomIn, ZoomOut } from "lucide-react";
import { zoomLimits, type ZoomBarProps } from "../contracts";
import {
  clampScale,
  scaleToSlider,
  sliderToScale,
  ZOOM_STEP,
} from "./viewport";
import "./zoom-bar.css";

/** Slider granularity: 100 positions across the whole zoom range. */
const STEP = 10;

export function ZoomBar({ scale, onScale, onFit }: ZoomBarProps) {
  const pps = clampScale(scale).pxPerSecond;
  // Round to the step so the browser never re-snaps a controlled value.
  const position = Math.round(scaleToSlider(scale) / STEP) * STEP;
  return (
    <div className="dkZoomBar" role="group" aria-label="Timeline zoom controls">
      <button
        type="button"
        aria-label="Zoom out"
        title="Zoom out"
        disabled={pps <= zoomLimits.min}
        onClick={() => onScale(clampScale(pps / ZOOM_STEP))}
      >
        <ZoomOut aria-hidden />
      </button>
      <input
        type="range"
        className="dkZoomSlider"
        aria-label="Timeline zoom"
        aria-valuetext={`${Math.round(pps)} px per second`}
        min={0}
        max={1000}
        step={STEP}
        value={position}
        onChange={(e) => onScale(sliderToScale(Number(e.target.value)))}
      />
      <button
        type="button"
        aria-label="Zoom in"
        title="Zoom in"
        disabled={pps >= zoomLimits.max}
        onClick={() => onScale(clampScale(pps * ZOOM_STEP))}
      >
        <ZoomIn aria-hidden />
      </button>
      <button
        type="button"
        className="dkZoomFit"
        title="Fit the whole show"
        onClick={onFit}
      >
        Fit
      </button>
    </div>
  );
}
