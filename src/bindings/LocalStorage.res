// Accessing window.localStorage itself can throw when the browser blocks storage.
type storage

@val @scope("window")
external storage: storage = "localStorage"

@send
external getItem: (storage, string) => Nullable.t<string> = "getItem"

@send
external setItem: (storage, string, string) => unit = "setItem"

@send
external removeItem: (storage, string) => unit = "removeItem"

type writeError = WriteFailed

let read = key =>
  try {
    storage->getItem(key)->Nullable.toOption
  } catch {
  | _ => None
  }

let write = (key, value) =>
  try {
    storage->setItem(key, value)
    Ok()
  } catch {
  | _ => Error(WriteFailed)
  }

let remove = key =>
  try {
    storage->removeItem(key)
    Ok()
  } catch {
  | _ => Error(WriteFailed)
  }
