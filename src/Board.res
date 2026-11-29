type t = {name: string}

type column = Task.status

let default = {name: "Task Board"}
let name = board => board.name
let columns = (_board: t): array<column> => [Todo, InProgress, Done]
let tasksForColumn = (column: column, tasks: array<Task.t>) =>
  tasks->Array.filter(task => task.status == column)
