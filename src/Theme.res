type t = Light | Dark

let storageKey = "task-list.theme"
let mediaQuery = ColorScheme.matchMedia("(prefers-color-scheme: dark)")

let system = () => mediaQuery->ColorScheme.matches ? Dark : Light

let subscribeToSystem = onChange => {
  mediaQuery->ColorScheme.addChangeListener(onChange)
  () => mediaQuery->ColorScheme.removeChangeListener(onChange)
}

let name = theme =>
  switch theme {
  | Light => "light"
  | Dark => "dark"
  }

let readOverride = () =>
  switch LocalStorage.read(storageKey) {
  | Some("light") => Some(Light)
  | Some("dark") => Some(Dark)
  | _ => None
  }

let select = theme =>
  if theme == system() {
    LocalStorage.remove(storageKey)->ignore
    None
  } else {
    LocalStorage.write(storageKey, name(theme))->ignore
    Some(theme)
  }

let apply = theme => ColorScheme.root->ColorScheme.setTheme(name(theme))

let initialize = () => apply(readOverride()->Option.getOr(system()))
