// Surfaces dock panel: the mapped surfaces list with select, show/hide, add,
// duplicate and delete, laid out for a dock (200–560px wide, 92–720px tall).
import { BoxSelect, Copy, Eye, EyeOff, Plus, Trash2 } from "lucide-react";
import { assigned, removeWarp } from "../../document";
import { clamp, warp } from "../../geometry";
import type { Studio } from "../../store";
import "./panels-b.css";

export function SurfacesPanel({ app }: { app: Studio }) {
  const warps = app.warps,
    slot = app.slot;
  // Surface edits also touch the active slot's selection, so they use a plain
  // edit (which syncs the slot bank back into the active scene), as before.
  function add() {
    if (!app.requestShapeCapacity(1)) return;
    const w = warp([
      { x: 0.32, y: 0.32 },
      { x: 0.68, y: 0.32 },
      { x: 0.68, y: 0.68 },
      { x: 0.32, y: 0.68 },
    ]);
    app.edit("Added surface", () => {
      warps.push(w);
      warps.forEach((v) => (v.isSelected = v === w));
      if (slot.selectedWarpIDs.length || slot.apexExplicitSelection)
        slot.selectedWarpIDs.push(w.warpID);
    });
  }
  function duplicate() {
    if (!app.requestShapeCapacity(1)) return;
    const source = app.selected,
      copy = structuredClone(source);
    copy.warpID = crypto.randomUUID();
    copy.apexFaceName = source.apexFaceName
      ? source.apexFaceName + " copy"
      : undefined;
    copy.points = copy.points.map((q) => ({
      x: clamp(q.x + 0.04),
      y: clamp(q.y + 0.04),
    }));
    copy.apexShapeGeometry.edgePoints.forEach(
      (e) => (e.id = crypto.randomUUID()),
    );
    app.edit("Duplicated " + copy.kind, () => {
      warps.push(copy);
      warps.forEach((v) => (v.isSelected = v === copy));
    });
  }
  return (
    <div className="dkSurfaces">
      <ul className="dkSurfacesList" aria-label="Surfaces list">
        {warps.map((w, i) => {
          const name = w.apexFaceName ?? w.kind + " " + (i + 1);
          return (
            // dtSurface stays as a hook for desktop.spec and paywall.spec.
            <li
              key={w.warpID}
              className={
                "dkSurfacesRow dtSurface" + (w.isSelected ? " on" : "")
              }
            >
              <button
                className="dkSurfacesMain"
                aria-pressed={w.isSelected}
                onClick={() => {
                  warps.forEach((v) => (v.isSelected = v === w));
                  app.refresh();
                }}
              >
                <BoxSelect />
                <span>
                  <strong title={name}>{name}</strong>
                  <small>
                    {assigned(slot, w) ? "Mapped to this slot" : "Unassigned"}
                  </small>
                </span>
              </button>
              <button
                className="dkSurfacesEye"
                aria-label={(w.isVisible ? "Hide " : "Show ") + name}
                title={w.isVisible ? "Hide" : "Show"}
                onClick={() =>
                  app.edit((w.isVisible ? "Hide " : "Show ") + w.kind, () => {
                    w.isVisible = !w.isVisible;
                  })
                }
              >
                {w.isVisible ? <Eye /> : <EyeOff />}
              </button>
            </li>
          );
        })}
      </ul>
      <div className="dkSurfacesBar">
        <button onClick={add} title="Add surface">
          <Plus />
          <span>Add</span>
        </button>
        <button onClick={duplicate} title="Duplicate selected surface">
          <Copy />
          <span>Duplicate</span>
        </button>
        <button
          className="dkSurfacesDelete"
          title="Delete selected surface"
          disabled={warps.length < 2}
          onClick={() =>
            app.edit("Removed surface", () => removeWarp(app.doc, app.selected))
          }
        >
          <Trash2 />
          <span>Delete</span>
        </button>
      </div>
    </div>
  );
}
