@react.component
let make = (~isOpen, ~onClose, ~onCreate, ~submitButtonRef=?) => {
  // A controlled close also queues a native close event. The parent already handled it.
  let handleNativeClose = () => {
    if isOpen {
      onClose()
    }
  }

  <Dialog isOpen onClose=handleNativeClose title="New task">
    {if isOpen {
      <TaskForm
        onSubmit=onCreate
        actions={<>
          <Button variant=#secondary onClick={_ => onClose()}> {React.string("Cancel")} </Button>
          <Button type_=#submit buttonRef=?submitButtonRef> {React.string("Create")} </Button>
        </>}
      />
    } else {
      React.null
    }}
  </Dialog>
}
