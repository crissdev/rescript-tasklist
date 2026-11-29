type status = Todo | InProgress | Done

type t = {
  id: string,
  title: string,
  description: string,
  createdDate: Date.t,
  status: status,
  modifiedDate: Date.t,
}

let statusLabel = status =>
  switch status {
  | Todo => "To Do"
  | InProgress => "In Progress"
  | Done => "Done"
  }

let create = (~id, ~title, ~description, ~date) => {
  id,
  title,
  description,
  createdDate: date,
  status: Todo,
  modifiedDate: date,
}

let update = (task, ~title, ~description, ~status, ~date) => {
  ...task,
  title,
  description,
  status,
  modifiedDate: date,
}
