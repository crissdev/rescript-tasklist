@react.component
let make = (~isOpen, ~taskTitle, ~onConfirm, ~onClose, ~confirmButtonRef=?) => {
  // A controlled close also queues a native close event. The parent already handled it.
  let handleNativeClose = () => {
    if isOpen {
      onClose()
    }
  }

  <Dialog isOpen onClose=handleNativeClose title="Delete task?" size=#sm>
    <p className="text-body wrap-anywhere">
      {React.string(`“${taskTitle}” will be removed from the board. This can't be undone.`)}
    </p>
    <div className="flex flex-wrap items-center justify-end gap-actions">
      <Button variant=#secondary onClick={_ => onClose()}> {React.string("Cancel")} </Button>
      <Button variant=#danger buttonRef=?confirmButtonRef onClick={_ => onConfirm()}>
        {React.string("Delete")}
      </Button>
    </div>
  </Dialog>
}
