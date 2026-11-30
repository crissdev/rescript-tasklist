@react.component
let make = (
  ~title: string,
  ~description="",
  ~style: CardStyle.t=Normal,
  ~isDragging=false,
  ~onDragStart=?,
) => {
  let layout = switch style {
  | Normal => "py-card-y"
  | Relaxed => "flex flex-col gap-card-stack py-card-y-relaxed"
  }

  let dragCursor = if onDragStart->Option.isSome {
    "cursor-grab active:cursor-grabbing"
  } else {
    ""
  }

  let elevation = if isDragging {
    "opacity-dragged shadow-none"
  } else {
    "shadow-card"
  }

  <li
    draggable={onDragStart->Option.isSome}
    onDragStart=?onDragStart
    dataTestId="task-card"
    className={`w-full rounded-card border border-border bg-surface px-card-x text-left ${elevation} ${layout} ${dragCursor}`}
  >
    <p className="line-clamp-card-title text-card-title text-ink wrap-anywhere">
      {React.string(title)}
    </p>
    {switch style {
    | Relaxed if description->String.trim != "" =>
      <p
        className="line-clamp-card-description text-card-description text-ink-muted whitespace-pre-line wrap-anywhere"
      >
        {React.string(description)}
      </p>
    | Normal | Relaxed => React.null
    }}
  </li>
}
