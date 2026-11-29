@react.component
let make: (
  ~initialTitle: string=?,
  ~initialDescription: string=?,
  ~onSubmit: (~title: string, ~description: string) => unit,
  ~children: React.element=?,
  ~actions: React.element,
) => Jsx.element
