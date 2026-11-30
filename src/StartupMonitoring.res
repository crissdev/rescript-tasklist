type t = {
  start: unit => unit,
  rootOptions: ReactDOMClient.rootOptions,
}

let prepare = (~load=() => import(Instrument.start), ()) => {
  let earlyListeners = BrowserEvents.makeAbortController()
  let loading = ref(None)

  let loadReporter = async () => {
    let reporter = try {
      let start = await load()
      Some(start())
    } catch {
    | _ => None
    }
    earlyListeners->BrowserEvents.abort
    reporter
  }

  // The first commit and any early errors share the same SDK load.
  let getReporter = () =>
    switch loading.contents {
    | Some(pending) => pending
    | None =>
      let pending = loadReporter()
      loading.contents = Some(pending)
      pending
    }

  // Each waiting callback delivers its error after Sentry takes over.
  let report = send =>
    getReporter()
    ->Promise.thenResolve(reporter => reporter->Option.forEach(send))
    ->Promise.catch(_ => Promise.resolve())
    ->ignore

  let onReactError = (error, info) => report(reporter => reporter.reactError(error, info))

  let options: BrowserEvents.listenerOptions = {signal: earlyListeners->BrowserEvents.signal}
  BrowserEvents.window->BrowserEvents.addErrorListener(
    event => report(reporter => reporter.browserError(event)),
    options,
  )
  BrowserEvents.window->BrowserEvents.addUnhandledRejectionListener(
    event => report(reporter => reporter.unhandledRejection(event.reason)),
    options,
  )

  {
    start: () => getReporter()->ignore,
    rootOptions: {
      onUncaughtError: (error, info) => {
        Console.error(error)
        onReactError(error, info)
      },
      onCaughtError: onReactError,
      onRecoverableError: onReactError,
    },
  }
}
