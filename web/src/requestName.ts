// Non-blocking rename dialog used in both Electron and browser layouts.
// Native window.prompt() stalls the projector render loop and does not exist
// in Electron, so every rename uses a modal <dialog>.
export function requestName(
  label: string,
  current: string,
  save: (name: string) => void,
) {
  const prior = document.activeElement as HTMLElement | null;
  const dialog = document.createElement("dialog");
  const form = document.createElement("form");
  const caption = document.createElement("label");
  const input = document.createElement("input");
  const actions = document.createElement("div");
  const cancel = document.createElement("button");
  const submit = document.createElement("button");
  dialog.className = "nameDialog";
  dialog.setAttribute("aria-label", label);
  dialog.addEventListener("keydown", (event) => event.stopPropagation());
  caption.textContent = label;
  input.value = current;
  caption.append(input);
  cancel.textContent = "Cancel";
  cancel.type = "button";
  cancel.onclick = () => dialog.close();
  submit.textContent = "Rename";
  submit.className = "on";
  actions.append(cancel, submit);
  form.append(caption, actions);
  form.onsubmit = (event) => {
    event.preventDefault();
    const name = input.value.trim();
    if (!name) return input.focus();
    dialog.close();
    save(name);
  };
  dialog.append(form);
  dialog.onclose = () => {
    dialog.remove();
    if (prior?.isConnected && prior !== document.body) prior.focus();
  };
  document.body.append(dialog);
  dialog.showModal();
  input.select();
}
