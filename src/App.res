type editPhase = Editing | ConfirmingDelete | Closed | Deleted
type editSelection = {id: string, phase: editPhase}
type dropTarget = {status: Task.status, placement: TaskState.placement}

let cardStyleStorageKey = "task-list.card-style.v1"

let loadCardStyle = () =>
  switch LocalStorage.read(cardStyleStorageKey) {
  | Some("relaxed") => CardStyle.Relaxed
  | _ => CardStyle.Normal
  }

@react.component
let make = (~onMount=?) => {
  React.useEffect1(() => {
    onMount->Option.forEach(start => start())
    None
  }, [onMount])

  let headingId = React.useId()
  let (cardStyle, setCardStyle) = React.useState(loadCardStyle)
  let (isCreateOpen, setIsCreateOpen) = React.useState(() => false)
  let (editSelection, setEditSelection) = React.useState(() => None)
  let selectedCard = React.useRef(Nullable.null)
  let newTaskButton = React.useRef(Nullable.null)
  let createButton = React.useRef(Nullable.null)
  let saveButton = React.useRef(Nullable.null)
  let deleteButton = React.useRef(Nullable.null)
  let activeDrag = React.useRef(None)
  let (draggedTaskId, setDraggedTaskId) = React.useState(() => None)
  let (dropTarget, setDropTarget) = React.useState(() => None)
  let (errorMessage, setErrorMessage) = React.useState(() => None)
  let {state, dispatch} = switch TaskContext.use() {
  | Some(context) => context
  | None => failwith("App requires TaskProvider")
  }
  let board = Board.default
  let changeCardStyle = (style: CardStyle.t) => {
    setCardStyle(_ => style)
    let value = switch style {
    | Normal => "normal"
    | Relaxed => "relaxed"
    }
    LocalStorage.write(cardStyleStorageKey, value)->ignore
  }
  let showSaveError = (button, message) => {
    // The native dialog restores focus to the element focused when it opened.
    button->Nullable.forEach(HtmlElement.focus)
    setErrorMessage(_ => Some(message))
  }
  let closeCreate = () => setIsCreateOpen(_ => false)
  let createTask = (~title, ~description) => {
    switch dispatch(Create({id: Crypto.randomUUID(), title, description, date: Date.make()})) {
    | Ok() => closeCreate()
    | Error(_) =>
      showSaveError(createButton.current, "The task could not be created. Please try again.")
    }
  }

  let editingTask = switch editSelection {
  | Some({id, phase: Editing | ConfirmingDelete}) => state.tasks->Array.find(task => task.id == id)
  | _ => None
  }
  let taskToDelete = switch editSelection {
  | Some({phase: ConfirmingDelete}) => editingTask
  | _ => None
  }
  let selectedCardRef = editSelection->Option.map(({id}) => (id, ReactDOM.Ref.domRef(selectedCard)))
  let openEdit = (task: Task.t) => setEditSelection(_ => Some({id: task.id, phase: Editing}))
  let setEditPhase = phase =>
    setEditSelection(current => current->Option.map(selection => {...selection, phase}))
  let closeEdit = () => setEditPhase(Closed)
  let openDelete = () => setEditPhase(ConfirmingDelete)
  let closeDelete = () => setEditPhase(Editing)

  let confirmDelete = () =>
    taskToDelete->Option.forEach(({id}) => {
      switch dispatch(Delete(id)) {
      | Ok() => setEditPhase(Deleted)
      | Error(_) =>
        showSaveError(deleteButton.current, "The task could not be deleted. Please try again.")
      }
    })

  let saveEdit = (~title, ~description, ~status) =>
    switch editingTask {
    | Some({id}) =>
      switch dispatch(Update({id, title, description, status, date: Date.make()})) {
      | Ok() => closeEdit()
      | Error(_) =>
        showSaveError(saveButton.current, "The task could not be saved. Please try again.")
      }
    | None => ()
    }

  React.useLayoutEffect1(() => {
    // Restore focus after the dialogs have closed and the board has updated.
    switch editSelection {
    | Some({phase: Closed}) => selectedCard.current->Nullable.forEach(HtmlElement.focus)
    | Some({phase: Deleted}) => newTaskButton.current->Nullable.forEach(HtmlElement.focus)
    | _ => ()
    }
    None
  }, [editSelection])

  let startDrag = (task: Task.t, event) => {
    let transfer = event->HtmlDrag.dataTransfer
    transfer->HtmlDrag.setData("application/x-task-list-card", "task")
    transfer->HtmlDrag.setEffectAllowed("move")
    activeDrag.current = Some(task.id)
  }
  // The first drag event occurs after the browser has captured the drag preview.
  let showDraggedCard = () =>
    switch activeDrag.current {
    | Some(id) => setDraggedTaskId(_ => Some(id))
    | None => ()
    }
  let endDrag = () => {
    activeDrag.current = None
    setDraggedTaskId(_ => None)
    setDropTarget(_ => None)
  }
  let allowDrop = (status, placement, event) =>
    switch activeDrag.current {
    | Some(_) =>
      ReactEvent.Mouse.preventDefault(event)
      event->HtmlDrag.dataTransfer->HtmlDrag.setDropEffect("move")
      setDropTarget(current => {
        let target = Some({status, placement})
        if current == target {
          current
        } else {
          target
        }
      })
    | None => ()
    }
  let leaveColumn = (status, event) => {
    if event->HtmlDrag.leavesTarget {
      setDropTarget(current =>
        switch current {
        | Some(target) if target.status == status => None
        | _ => current
        }
      )
    }
  }
  let dropTask = (status, placement, event) =>
    switch activeDrag.current {
    | Some(id) =>
      ReactEvent.Mouse.preventDefault(event)
      endDrag()
      if dispatch(Move({id, status, placement, date: Date.make()}))->Result.isError {
        setErrorMessage(_ => Some("The task could not be moved. Please try again."))
      }
    | None => ()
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
          <ThemeToggle
            onSaveError={button =>
              showSaveError(
                button,
                "Your theme preference could not be saved. It may reset when you reload.",
              )}
          />
          <CardStyleSwitch cardStyle onChange={changeCardStyle} />
          <Button
            dataTestId="new-task"
            buttonRef={ReactDOM.Ref.domRef(newTaskButton)}
            onClick={_ => setIsCreateOpen(_ => true)}
          >
            {React.string("New task")}
          </Button>
        </div>
      </header>
      <div
        role="region"
        dataTestId="board-columns"
        ariaLabelledby={headingId}
        tabIndex=0
        onDrag={_ => showDraggedCard()}
        onDragEnd={_ => endDrag()}
        className="flex flex-1 items-stretch gap-columns overflow-x-auto focus-visible:outline-focus focus-visible:outline-offset-focus focus-visible:outline-focus-ring"
      >
        {Board.columns(board)
        ->Array.map(status => {
          let dropPlacement = switch dropTarget {
          | Some(target) if target.status == status => Some(target.placement)
          | _ => None
          }
          <div key={Task.statusLabel(status)} className="flex min-w-column flex-1 flex-col">
            <Column
              status
              cardStyle
              tasks={Board.tasksForColumn(status, state.tasks)}
              ?dropPlacement
              onDragOver={(placement, event) => allowDrop(status, placement, event)}
              onDragLeave={leaveColumn(status, _)}
              onDrop={(placement, event) => dropTask(status, placement, event)}
              ?draggedTaskId
              onCardDragStart=startDrag
              onCardClick=openEdit
              ?selectedCardRef
            />
          </div>
        })
        ->React.array}
      </div>
    </div>
    <CreateTaskDialog
      isOpen={isCreateOpen}
      onClose={closeCreate}
      onCreate={createTask}
      submitButtonRef={ReactDOM.Ref.domRef(createButton)}
    />
    <EditTaskDialog
      task=editingTask
      onSave=saveEdit
      onClose=closeEdit
      onDelete=openDelete
      submitButtonRef={ReactDOM.Ref.domRef(saveButton)}
    />
    <DeleteTaskDialog
      isOpen={taskToDelete->Option.isSome}
      taskTitle={taskToDelete->Option.mapOr("", task => task.title)}
      onConfirm=confirmDelete
      onClose=closeDelete
      confirmButtonRef={ReactDOM.Ref.domRef(deleteButton)}
    />
    <ErrorDialog
      isOpen={errorMessage->Option.isSome}
      message={errorMessage->Option.getOr("")}
      onClose={() => setErrorMessage(_ => None)}
    />
  </main>
}
