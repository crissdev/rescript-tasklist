let onCardTarget = (handleTarget, id, event) => {
  ReactEvent.Mouse.stopPropagation(event)
  let placement = if HtmlDrag.isAboveMidpoint(event) {
    TaskState.Before(id)
  } else {
    TaskState.After(id)
  }
  handleTarget(placement, event)
}

@react.component
let make = (
  ~status: Task.status,
  ~tasks: array<Task.t>,
  ~cardStyle: CardStyle.t=Normal,
  ~dropPlacement: option<TaskState.placement>=?,
  ~onDragOver=?,
  ~onDragLeave=?,
  ~onDrop=?,
  ~draggedTaskId=?,
  ~onCardDragStart=?,
  ~onCardClick=?,
  ~selectedCardRef=?,
) => {
  let headingId = React.useId()
  let (dotClass, testId) = switch status {
  | Todo => ("bg-status-todo", "column-todo")
  | InProgress => ("bg-status-in-progress", "column-in-progress")
  | Done => ("bg-status-done", "column-done")
  }

  let surface = if dropPlacement->Option.isSome {
    "bg-drop-surface outline-drop outline-dashed outline-offset-(--outline-offset-drop) outline-drop-accent"
  } else {
    "bg-surface-muted"
  }

  <section
    ariaLabelledby={headingId}
    dataTestId={testId}
    onDragOver=?{onDragOver->Option.map(handle => handle(TaskState.Append, _))}
    ?onDragLeave
    onDrop=?{onDrop->Option.map(handle => handle(TaskState.Append, _))}
    className={`flex flex-1 flex-col gap-column-stack rounded-column p-column-inset ${surface}`}
  >
    <h2 id={headingId} className="flex items-center gap-heading text-column-title text-ink">
      <span ariaHidden=true className={`size-status-dot rounded-full ${dotClass}`} />
      {React.string(Task.statusLabel(status))}
    </h2>
    {if tasks->Array.length == 0 {
      <p
        className="rounded-card border border-dashed border-border-strong px-card-x py-empty-y text-center text-caption text-ink-muted"
      >
        {React.string("No tasks")}
      </p>
    } else {
      <ul className="flex flex-col gap-cards">
        {tasks
        ->Array.map(task => {
          let buttonRef = switch selectedCardRef {
          | Some((id, buttonRef)) if id == task.id => Some(buttonRef)
          | _ => None
          }
          let insertionMarker = switch dropPlacement {
          | Some(Before(id)) if id == task.id => Some(#above)
          | Some(After(id)) if id == task.id => Some(#below)
          | _ => None
          }
          <TaskCard
            key={task.id}
            title={task.title}
            description={task.description}
            style={cardStyle}
            isDragging={draggedTaskId == Some(task.id)}
            ?insertionMarker
            onDragOver=?{onDragOver->Option.map(handle => onCardTarget(handle, task.id, _))}
            onDrop=?{onDrop->Option.map(handle => onCardTarget(handle, task.id, _))}
            onDragStart=?{onCardDragStart->Option.map(start => start(task, _))}
            onClick=?{onCardClick->Option.map(click => _ => click(task))}
            ?buttonRef
          />
        })
        ->React.array}
      </ul>
    }}
  </section>
}
