type t = {tasks: array<Task.t>}

type placement = Before(string) | After(string) | Append

type action =
  | Create({id: string, title: string, description: string, date: Date.t})
  | Update({id: string, title: string, description: string, status: Task.status, date: Date.t})
  | Move({id: string, status: Task.status, placement: placement, date: Date.t})
  | Delete(string)

let initial = {tasks: []}

let relocate = (tasks, task, ~from, ~before) => {
  let index = if from < before {
    before - 1
  } else {
    before
  }
  let reordered = tasks->Array.copy
  reordered->Array.splice(~start=from, ~remove=1, ~insert=[])
  reordered->Array.splice(~start=index, ~remove=0, ~insert=[task])
  reordered
}

let move = (state, id, status, placement, date) =>
  switch state.tasks->Array.find(task => task.id == id) {
  | None => state
  | Some(task) =>
    let column = Board.tasksForColumn(status, state.tasks)
    let indexOf = id => column->Array.findIndexOpt(task => task.id == id)
    let insertionIndex = switch placement {
    | Before(id) => indexOf(id)
    | After(id) => indexOf(id)->Option.map(index => index + 1)
    | Append => Some(column->Array.length)
    }
    switch insertionIndex {
    | None => state
    | Some(index) =>
      // Both boundaries of the source card leave it in the same position.
      let source = column->Array.indexOf(task)
      if source >= 0 && (index == source || index == source + 1) {
        state
      } else {
        let before =
          column
          ->Array.get(index)
          ->Option.mapOr(state.tasks->Array.length, Array.indexOf(state.tasks, _))
        let moved = if task.status == status {
          task
        } else {
          {...task, status, modifiedDate: date}
        }
        {tasks: relocate(state.tasks, moved, ~from=state.tasks->Array.indexOf(task), ~before)}
      }
    }
  }

let reducer = (state, action) =>
  switch action {
  | Create({id, title, description, date}) => {
      tasks: [Task.create(~id, ~title, ~description, ~date)]->Array.concat(state.tasks),
    }
  | Update({id, title, description, status, date}) =>
    switch state.tasks->Array.find(task => task.id == id) {
    | None => state
    | Some(task) =>
      let updated = Task.update(task, ~title, ~description, ~status, ~date)
      let from = state.tasks->Array.indexOf(task)
      let before = if task.status == status {
        from
      } else {
        0
      }
      {tasks: relocate(state.tasks, updated, ~from, ~before)}
    }
  | Move({id, status, placement, date}) => move(state, id, status, placement, date)
  | Delete(id) =>
    if state.tasks->Array.some(task => task.id == id) {
      {tasks: state.tasks->Array.filter(task => task.id != id)}
    } else {
      state
    }
  }
