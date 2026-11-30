// Set up and inspect the real browser storage independently of the app binding.
type window
type storage

@val
external window: window = "window"

@val @scope("window")
external storage: storage = "localStorage"

@val @scope("Storage")
external prototype: storage = "prototype"

@send
external getItem: (storage, string) => Nullable.t<string> = "getItem"

@send
external setItem: (storage, string, string) => unit = "setItem"

@send
external removeItem: (storage, string) => unit = "removeItem"

@module("vitest") @scope("vi")
external spyOnSetItem: (storage, [#setItem]) => Vitest.Mock.t<(string, string) => unit> = "spyOn"

@module("vitest") @scope("vi")
external spyOnStorage: (window, [#localStorage], @as("get") _) => Vitest.Mock.t<unit => storage> =
  "spyOn"

let read = key => storage->getItem(key)->Nullable.toOption
let write = (key, value) => storage->setItem(key, value)
let remove = key => storage->removeItem(key)

let failWrites = () =>
  spyOnSetItem(prototype, #setItem)
  ->Vitest.Mock.mockImplementation((_, _) => failwith("Storage write failed"))
  ->ignore

let blockAccess = () =>
  spyOnStorage(window, #localStorage)
  ->Vitest.Mock.mockImplementation(() => failwith("Storage access blocked"))
  ->ignore
