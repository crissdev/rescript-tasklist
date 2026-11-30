@react.component
let make: (
  ~isOpen: bool,
  ~taskTitle: string,
  ~onConfirm: unit => unit,
  ~onClose: unit => unit,
  ~confirmButtonRef: ReactDOM.Ref.t=?,
) => Jsx.element
