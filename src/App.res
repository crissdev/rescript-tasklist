@react.component
let make = () => {
  let headingId = React.useId()
  let (cardStyle, setCardStyle) = React.useState(() => CardStyle.Normal)
  let (isCreateOpen, setIsCreateOpen) = React.useState(() => false)
  let {state, dispatch} = switch TaskContext.use() {
  | Some(context) => context
  | None => failwith("App requires TaskProvider")
  }
  let board = Board.default
  let closeCreate = () => setIsCreateOpen(_ => false)
  let createTask = (~title, ~description) => {
    dispatch(Create({id: Crypto.randomUUID(), title, description, date: Date.make()}))->ignore
    closeCreate()
  }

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
        <div className="flex flex-wrap items-center gap-toolbar">
          <CardStyleSwitch cardStyle onChange={style => setCardStyle(_ => style)} />
          <Button dataTestId="new-task" onClick={_ => setIsCreateOpen(_ => true)}>
            {React.string("New task")}
          </Button>
        </div>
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
            <Column status cardStyle tasks={Board.tasksForColumn(status, state.tasks)} />
          </div>
        )
        ->React.array}
      </div>
    </div>
    <CreateTaskDialog isOpen={isCreateOpen} onClose={closeCreate} onCreate={createTask} />
  </main>
}
