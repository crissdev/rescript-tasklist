@react.component
let make = (~onSaveError) => {
  let button = React.useRef(Nullable.null)
  let system = React.useSyncExternalStore(
    ~subscribe=Theme.subscribeToSystem,
    ~getSnapshot=Theme.system,
  )
  let (override, setOverride) = React.useState(Theme.readOverride)
  let active = override->Option.getOr(system)
  let isDark = active == Theme.Dark

  React.useLayoutEffect1(() => {
    Theme.apply(active)
    None
  }, [active])

  let toggle = _ => {
    let (preference, persistence) = Theme.select(isDark ? Theme.Light : Theme.Dark)
    setOverride(_ => preference)
    if persistence->Result.isError {
      onSaveError(button.current)
    }
  }

  <button
    ref={ReactDOM.Ref.domRef(button)}
    type_="button"
    ariaLabel="Dark theme"
    ariaPressed={isDark ? #"true" : #"false"}
    dataTestId="theme-toggle"
    onClick={toggle}
    className="inline-flex cursor-pointer items-center justify-center rounded-control border border-border-strong bg-surface p-button-y text-ink transition-[background-color] hover:bg-surface-hover focus-visible:outline-focus focus-visible:outline-offset-focus focus-visible:outline-focus-ring"
  >
    <span ariaHidden=true className="inline-grid size-5 place-items-center text-lg leading-none">
      {React.string(isDark ? "☾" : "☀︎")}
    </span>
  </button>
}
