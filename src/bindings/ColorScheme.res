// The browser's live system preference and the document root's active theme.
type mediaQuery

@val @scope("window")
external matchMedia: string => mediaQuery = "matchMedia"

@get external matches: mediaQuery => bool = "matches"

@send
external addChangeListener: (mediaQuery, @as("change") _, unit => unit) => unit = "addEventListener"

@send
external removeChangeListener: (mediaQuery, @as("change") _, unit => unit) => unit =
  "removeEventListener"

@val @scope("document")
external root: Dom.element = "documentElement"

@send
external setTheme: (Dom.element, @as("data-theme") _, string) => unit = "setAttribute"
