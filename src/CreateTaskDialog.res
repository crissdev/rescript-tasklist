@react.component
let make = (~isOpen, ~onClose, ~onCreate) =>
  <Dialog isOpen onClose title="New task">
    {if isOpen {
      <TaskForm
        onSubmit=onCreate
        actions={<>
          <Button variant=#secondary onClick={_ => onClose()}> {React.string("Cancel")} </Button>
          <Button type_=#submit> {React.string("Create")} </Button>
        </>}
      />
    } else {
      React.null
    }}
  </Dialog>
