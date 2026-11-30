@react.component
let make: (
  ~status: Task.status,
  ~tasks: array<Task.t>,
  ~cardStyle: CardStyle.t=?,
  ~dropPlacement: TaskState.placement=?,
  ~onDragOver: (TaskState.placement, ReactEvent.Mouse.t) => unit=?,
  ~onDragLeave: ReactEvent.Mouse.t => unit=?,
  ~onDrop: (TaskState.placement, ReactEvent.Mouse.t) => unit=?,
  ~draggedTaskId: string=?,
  ~onCardDragStart: (Task.t, ReactEvent.Mouse.t) => unit=?,
  ~onCardClick: Task.t => unit=?,
  ~selectedCardRef: (string, ReactDOM.Ref.t)=?,
) => Jsx.element
