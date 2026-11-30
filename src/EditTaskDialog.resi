@react.component
let make: (
  ~task: option<Task.t>,
  ~onSave: (~title: string, ~description: string, ~status: Task.status) => unit,
  ~onClose: unit => unit,
  ~onDelete: unit => unit,
  ~submitButtonRef: ReactDOM.Ref.t=?,
) => Jsx.element
