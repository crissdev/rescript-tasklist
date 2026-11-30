%%raw("import './index.css'")

switch ReactDOM.querySelector("#root") {
| Some(domElement) =>
  Theme.initialize()
  let monitoring = switch ViteEnv.importMeta.env.sentryDsn {
  | Some(dsn) if dsn != "" => Some(StartupMonitoring.prepare())
  | _ => None
  }
  let root = switch monitoring {
  | Some(monitoring) => ReactDOMClient.createRoot(domElement, monitoring.rootOptions)
  | None => ReactDOM.Client.createRoot(domElement)
  }
  let onMount = monitoring->Option.map(monitoring => monitoring.start)

  root->ReactDOM.Client.Root.render(
    <React.StrictMode>
      <TaskProvider>
        <App ?onMount />
      </TaskProvider>
    </React.StrictMode>,
  )
| None => ()
}
