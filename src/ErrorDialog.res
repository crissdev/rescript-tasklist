@react.component
let make = (~isOpen, ~message, ~onClose) =>
  <Dialog isOpen onClose ariaLabel=message>
    <p> {React.string(message)} </p>
    <form method="dialog">
      <Button type_=#submit> {React.string("OK")} </Button>
    </form>
  </Dialog>
