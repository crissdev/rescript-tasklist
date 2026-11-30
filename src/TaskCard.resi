@react.component
let make: (
  ~title: string,
  ~description: string=?,
  ~style: CardStyle.t=?,
  ~isDragging: bool=?,
  ~insertionMarker: [#above | #below]=?,
  ~onDragStart: ReactEvent.Mouse.t => unit=?,
  ~onDragOver: ReactEvent.Mouse.t => unit=?,
  ~onDrop: ReactEvent.Mouse.t => unit=?,
  ~onClick: ReactEvent.Mouse.t => unit=?,
  ~buttonRef: ReactDOM.Ref.t=?,
) => Jsx.element
