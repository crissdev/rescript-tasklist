let storageKey = "task-list.tasks.v1"

let loadState = (): TaskState.t =>
  switch LocalStorage.read(storageKey)->Option.flatMap(TaskCodec.decode) {
  | Some(tasks) => {TaskState.tasks: tasks}
  | None => TaskState.initial
  }

@react.component
let make = (~children) => {
  let (state, setState) = React.useState(loadState)
  // Dispatches can run before React renders again. Start each from the last successful save.
  let savedState = React.useRef(state)
  let dispatch = React.useCallback0(action => {
    let nextState = TaskState.reducer(savedState.current, action)
    if nextState === savedState.current {
      Ok()
    } else {
      switch LocalStorage.write(storageKey, TaskCodec.encode(nextState.tasks)) {
      | Ok() =>
        savedState.current = nextState
        setState(_ => nextState)
        Ok()
      | Error(error) => Error(error)
      }
    }
  })
  <TaskContext.Provider value={Some({state, dispatch})}> {children} </TaskContext.Provider>
}
