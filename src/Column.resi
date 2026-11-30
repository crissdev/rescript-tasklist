@react.component
let make: (
  ~status: Task.status,
  ~tasks: array<Task.t>,
  ~cardStyle: CardStyle.t=?,
  ~isDropTarget: bool=?,
  ~draggedTaskId: string=?,
  ~onCardDragStart: (Task.t, ReactEvent.Mouse.t) => unit=?,
  ~onCardClick: Task.t => unit=?,
  ~selectedCardRef: (string, ReactDOM.Ref.t)=?,
) => Jsx.element
