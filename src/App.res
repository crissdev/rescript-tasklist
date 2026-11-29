@react.component
let make = () => {
  let headingId = React.useId()
  let context = TaskContext.use()
  let tasks = switch context {
  | Some({state}) => state.tasks
  | None => failwith("App requires TaskProvider")
  }
  let board = Board.default

  <main className="flex min-h-screen flex-col bg-canvas p-page text-ink">
    <div className="mx-auto flex w-full max-w-board flex-1 flex-col gap-section">
      <header className="flex flex-wrap items-center justify-between gap-toolbar">
        <h1
          id={headingId}
          dataTestId="board-heading"
          className="text-board-title text-ink wrap-anywhere"
        >
          {React.string(Board.name(board))}
        </h1>
      </header>
      <div
        role="region"
        dataTestId="board-columns"
        ariaLabelledby={headingId}
        tabIndex=0
        className="flex flex-1 items-stretch gap-columns overflow-x-auto focus-visible:outline-focus focus-visible:outline-offset-focus focus-visible:outline-focus-ring"
      >
        {Board.columns(board)
        ->Array.map(status =>
          <div key={Task.statusLabel(status)} className="flex min-w-column flex-1 flex-col">
            <Column status tasks={Board.tasksForColumn(status, tasks)} />
          </div>
        )
        ->React.array}
      </div>
    </div>
  </main>
}
