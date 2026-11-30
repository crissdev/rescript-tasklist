// Window error events whose listeners can be removed together via an abort signal.
type abortController
type abortSignal
type listenerOptions = {signal: abortSignal}
type rejectionEvent = {reason: unknown}

@val external window: Dom.window = "window"
@new external makeAbortController: unit => abortController = "AbortController"
@get external signal: abortController => abortSignal = "signal"
@send external abort: abortController => unit = "abort"

@get external error: Dom.errorEvent => Nullable.t<unknown> = "error"
@get external message: Dom.errorEvent => string = "message"

@send
external addErrorListener: (
  Dom.window,
  @as("error") _,
  Dom.errorEvent => unit,
  listenerOptions,
) => unit = "addEventListener"

@send
external addUnhandledRejectionListener: (
  Dom.window,
  @as("unhandledrejection") _,
  rejectionEvent => unit,
  listenerOptions,
) => unit = "addEventListener"
