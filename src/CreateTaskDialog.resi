@react.component
let make: (
  ~isOpen: bool,
  ~onClose: unit => unit,
  ~onCreate: (~title: string, ~description: string) => unit,
  ~submitButtonRef: ReactDOM.Ref.t=?,
) => Jsx.element
