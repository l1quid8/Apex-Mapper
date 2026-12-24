// Windows throttles a minimized editor to about 1 fps, even with Electron's
// backgroundThrottling off. The projector window keeps its full rate, so while
// one is open either window may start the next frame.
let output: Window | null = null;

export function setOutputWindow(win: Window | null) {
  output = win;
}

/**
 * Runs the callback once, on the next frame of the editor or the live output,
 * whichever comes first. The editor stays scheduled, so closing the output
 * cannot stall the caller. Returns a cancel function.
 */
export function nextFrame(callback: (now: number) => void) {
  const other = output && !output.closed ? output : null;
  let second = 0;
  const first = requestAnimationFrame((now) => {
    other?.cancelAnimationFrame(second);
    callback(now);
  });
  if (other) {
    // Each window counts from its own start time; report the editor's.
    const offset = other.performance.timeOrigin - performance.timeOrigin;
    second = other.requestAnimationFrame((now) => {
      cancelAnimationFrame(first);
      callback(now + offset);
    });
  }
  return () => {
    cancelAnimationFrame(first);
    other?.cancelAnimationFrame(second);
  };
}
