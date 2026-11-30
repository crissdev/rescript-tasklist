@react.component
let make = (
  ~title: string,
  ~description="",
  ~style: CardStyle.t=Normal,
  ~isDragging=false,
  ~insertionMarker=?,
  ~onDragStart=?,
  ~onDragOver=?,
  ~onDrop=?,
  ~onClick=?,
  ~buttonRef=?,
) => {
  let layout = switch style {
  | Normal => "block py-card-y"
  | Relaxed => "flex flex-col gap-card-stack py-card-y-relaxed"
  }

  let dragCursor = if onDragStart->Option.isSome {
    "cursor-grab active:cursor-grabbing"
  } else {
    "cursor-pointer"
  }

  let elevation = if isDragging {
    "opacity-dragged shadow-none"
  } else {
    "shadow-card hover:shadow-card-hover"
  }

  <li className="relative">
    <button
      type_="button"
      ref=?buttonRef
      ariaLabel=title
      draggable={onDragStart->Option.isSome}
      ?onDragStart
      ?onDragOver
      ?onDrop
      ?onClick
      dataTestId="task-card"
      className={`w-full rounded-card border border-border bg-surface px-card-x text-left focus-visible:outline-focus focus-visible:outline-offset-focus focus-visible:outline-focus-ring ${elevation} ${layout} ${dragCursor}`}
    >
      <span className="line-clamp-card-title text-card-title text-ink wrap-anywhere">
        {React.string(title)}
      </span>
      {switch style {
      | Relaxed if description->String.trim != "" =>
        <span
          className="line-clamp-card-description text-card-description text-ink-muted whitespace-pre-line wrap-anywhere"
        >
          {React.string(description)}
        </span>
      | Normal | Relaxed => React.null
      }}
    </button>
    {insertionMarker
    ->Option.map(side => {
      let position = switch side {
      | #above => "top-0 -translate-y-full"
      | #below => "bottom-0 translate-y-full"
      }
      <span
        ariaHidden=true
        dataTestId="task-insertion-marker"
        className={`pointer-events-none absolute inset-x-0 h-0.5 rounded-full bg-drop-accent ${position}`}
      />
    })
    ->Option.getOr(React.null)}
  </li>
}
