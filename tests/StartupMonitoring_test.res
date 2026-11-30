open Vitest

external asUnknown: 'a => unknown = "%identity"

test(
  "shares a pending SDK load and forwards React errors with their component stacks",
  async () => {
    let loadCount = ref(0)
    let reported = []
    let finishLoad = ref(_ => ())
    let pending = Promise.make((resolve, _) => finishLoad.contents = resolve)
    let monitoring = StartupMonitoring.prepare(~load=() => {
      loadCount.contents = loadCount.contents + 1
      pending
    }, ())

    let caught = monitoring.rootOptions.onCaughtError->Option.getOrThrow
    let recoverable = monitoring.rootOptions.onRecoverableError->Option.getOrThrow
    caught(asUnknown("startup failure"), {componentStack: "at TaskProvider"})
    Expect.value(loadCount.contents)->Expect.toEqual(1)

    monitoring.start()
    monitoring.start()
    recoverable(asUnknown("recovered"), {componentStack: "at App"})
    Expect.value(reported)->Expect.toEqual([])

    finishLoad.contents((): Instrument.reporter => {
      reactError: (error, info) => reported->Array.push((error, info.componentStack))->ignore,
      browserError: _ => (),
      unhandledRejection: _ => (),
    })

    await Mock.waitFor(() =>
      Expect.value(reported)->Expect.toEqual([
        (asUnknown("startup failure"), Some("at TaskProvider")),
        (asUnknown("recovered"), Some("at App")),
      ])
    )
    Expect.value(loadCount.contents)->Expect.toEqual(1)
  },
)
