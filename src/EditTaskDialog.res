module EditTaskForm = {
  @react.component
  let make = (~task: Task.t, ~onSave, ~onClose, ~onDelete, ~submitButtonRef=?) => {
    let (status, setStatus) = React.useState(() => task.status)

    <TaskForm
      initialTitle=task.title
      initialDescription=task.description
      onSubmit={(~title, ~description) => onSave(~title, ~description, ~status)}
      actions={<>
        <div className="min-[22rem]:mr-auto">
          <Button variant=#danger type_=#button onClick={_ => onDelete()}>
            {React.string("Delete")}
          </Button>
        </div>
        <Button variant=#secondary onClick={_ => onClose()}> {React.string("Cancel")} </Button>
        <Button type_=#submit buttonRef=?submitButtonRef> {React.string("Save")} </Button>
      </>}
    >
      <StatusSelect value=status onChange={value => setStatus(_ => value)} />
    </TaskForm>
  }
}

@react.component
let make = (~task: option<Task.t>, ~onSave, ~onClose, ~onDelete, ~submitButtonRef=?) => {
  let isOpen = task->Option.isSome
  // A controlled close also queues a native close event. The parent already handled it.
  let handleNativeClose = () => {
    if isOpen {
      onClose()
    }
  }

  <Dialog isOpen onClose=handleNativeClose title="Edit task">
    {switch task {
    | Some(task) => <EditTaskForm key=task.id task onSave onClose onDelete ?submitButtonRef />
    | None => React.null
    }}
  </Dialog>
}
