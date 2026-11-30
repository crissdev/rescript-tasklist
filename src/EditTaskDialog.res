module EditTaskForm = {
  @react.component
  let make = (~task: Task.t, ~onSave, ~onClose) => {
    let (status, setStatus) = React.useState(() => task.status)

    <TaskForm
      initialTitle=task.title
      initialDescription=task.description
      onSubmit={(~title, ~description) => onSave(~title, ~description, ~status)}
      actions={<>
        <Button variant=#secondary onClick={_ => onClose()}> {React.string("Cancel")} </Button>
        <Button type_=#submit> {React.string("Save")} </Button>
      </>}
    >
      <StatusSelect value=status onChange={value => setStatus(_ => value)} />
    </TaskForm>
  }
}

@react.component
let make = (~task: option<Task.t>, ~onSave, ~onClose) => {
  let isOpen = task->Option.isSome
  // A controlled close also queues a native close event. The parent already handled it.
  let handleNativeClose = () => {
    if isOpen {
      onClose()
    }
  }

  <Dialog isOpen onClose=handleNativeClose title="Edit task">
    {switch task {
    | Some(task) => <EditTaskForm key=task.id task onSave onClose />
    | None => React.null
    }}
  </Dialog>
}
