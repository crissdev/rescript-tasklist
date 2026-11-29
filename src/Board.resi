// The only board has a fixed set of columns, so duplicate statuses cannot be constructed.
type t
type column = Task.status

let default: t
let name: t => string
let columns: t => array<column>
let tasksForColumn: (column, array<Task.t>) => array<Task.t>
