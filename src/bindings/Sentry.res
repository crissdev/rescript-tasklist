// Bindings for the subset of `@sentry/react` the app uses.
// https://docs.sentry.io/platforms/javascript/guides/react/

type integration

// https://docs.sentry.io/platforms/javascript/guides/react/configuration/options/
type options = {
  dsn?: string,
  environment?: string,
  release?: string,
  integrations?: array<integration>,
  tracesSampleRate?: float,
}

@module("@sentry/react") external init: options => unit = "init"

@module("@sentry/react")
external browserTracingIntegration: unit => integration = "browserTracingIntegration"

@module("@sentry/react")
external consoleLoggingIntegration: unit => integration = "consoleLoggingIntegration"

type mechanism = {@as("type") kind: string, handled: bool}
type eventHint = {mechanism: mechanism}

@module("@sentry/react")
external captureException: ('error, eventHint) => string = "captureException"

@module("@sentry/react")
external reactErrorHandler: unit => ReactDOMClient.rootErrorHandler = "reactErrorHandler"
