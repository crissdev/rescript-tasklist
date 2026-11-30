type t = {tasks: array<Task.t>}

type action =
  | Create({id: string, title: string, description: string, date: Date.t})
  | Update({id: string, title: string, description: string, status: Task.status, date: Date.t})
  | Move({id: string, status: Task.status, date: Date.t})
  | Delete(string)

let initial = {tasks: []}

let reducer = (state, action) =>
  switch action {
  | Create({id, title, description, date}) => {
      tasks: state.tasks->Array.concat([Task.create(~id, ~title, ~description, ~date)]),
    }
  | Update({id, title, description, status, date}) =>
    if state.tasks->Array.some(task => task.id == id) {
      {
        tasks: state.tasks->Array.map(task =>
          if task.id == id {
            Task.update(task, ~title, ~description, ~status, ~date)
          } else {
            task
          }
        ),
      }
    } else {
      state
    }
  | Move({id, status, date}) =>
    if state.tasks->Array.some(task => task.id == id && task.status != status) {
      {
        tasks: state.tasks->Array.map(task =>
          if task.id == id {
            {...task, status, modifiedDate: date}
          } else {
            task
          }
        ),
      }
    } else {
      state
    }
  | Delete(id) =>
    if state.tasks->Array.some(task => task.id == id) {
      {tasks: state.tasks->Array.filter(task => task.id != id)}
    } else {
      state
    }
  }
