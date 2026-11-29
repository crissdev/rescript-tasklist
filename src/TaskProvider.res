@react.component
let make = (~children) => {
  let (state, dispatch) = React.useReducer(TaskState.reducer, TaskState.initial)
  <TaskContext.Provider value={Some({state, dispatch})}> {children} </TaskContext.Provider>
}
