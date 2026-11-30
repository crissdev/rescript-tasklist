type value = {
  state: TaskState.t,
  dispatch: TaskState.action => result<unit, LocalStorage.writeError>,
}
let context: React.Context.t<option<value>> = React.createContext(None)

module Provider = {
  let make = React.Context.provider(context)
}

let use = () => React.useContext(context)
