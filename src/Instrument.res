// Sentry is disabled when `VITE_SENTRY_DSN` is unset, for example in tests and CI.
let init = () => {
  let env = ViteEnv.importMeta.env
  Sentry.init({
    dsn: ?env.sentryDsn,
    environment: env.vercelEnv->Option.getOr(env.mode),
    release: ?env.vercelGitCommitSha,
    integrations: [Sentry.browserTracingIntegration(), Sentry.consoleLoggingIntegration()],
    tracesSampleRate: env.dev ? 1.0 : 0.1,
  })
}

type reporter = {
  reactError: ReactDOMClient.rootErrorHandler,
  browserError: Dom.errorEvent => unit,
  unhandledRejection: unknown => unit,
}

let captureUnhandled = (error, kind) =>
  Sentry.captureException(error, {mechanism: {kind, handled: false}})->ignore

let start = () => {
  init()
  {
    reactError: Sentry.reactErrorHandler(),
    browserError: event => {
      let kind = "auto.browser.global_handlers.onerror"
      switch event->BrowserEvents.error->Nullable.toOption {
      | Some(error) => captureUnhandled(error, kind)
      | None => captureUnhandled(event->BrowserEvents.message, kind)
      }
    },
    unhandledRejection: reason =>
      captureUnhandled(reason, "auto.browser.global_handlers.onunhandledrejection"),
  }
}
