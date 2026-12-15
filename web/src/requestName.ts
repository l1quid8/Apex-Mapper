// Electron has no window.prompt. Keep the native prompt in browser layouts.
export function requestName(
  label: string,
  current: string,
  save: (name: string) => void,
) {
  if (!window.mapperDisplays) {
    const name = prompt(label, current)?.trim();
    if (name) save(name);
    return;
  }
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
  dialog.onclose = () => dialog.remove();
  document.body.append(dialog);
  dialog.showModal();
  input.select();
}
