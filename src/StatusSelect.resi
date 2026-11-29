@react.component
let make: (
  ~value: Task.status,
  ~onChange: Task.status => unit,
  ~dataTestId: string=?,
) => Jsx.element
