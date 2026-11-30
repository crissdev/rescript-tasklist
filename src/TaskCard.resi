@react.component
let make: (
  ~title: string,
  ~description: string=?,
  ~style: CardStyle.t=?,
  ~isDragging: bool=?,
  ~onDragStart: ReactEvent.Mouse.t => unit=?,
  ~onClick: ReactEvent.Mouse.t => unit=?,
  ~buttonRef: ReactDOM.Ref.t=?,
) => Jsx.element
