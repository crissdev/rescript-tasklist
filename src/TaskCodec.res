let encodeStatus = (status: Task.status) =>
  switch status {
  | Todo => "todo"
  | InProgress => "in-progress"
  | Done => "done"
  }

let encodeTask = (task: Task.t): JSON.t => Object(
  Dict.fromArray([
    ("id", JSON.String(task.id)),
    ("title", JSON.String(task.title)),
    ("description", JSON.String(task.description)),
    ("status", JSON.String(encodeStatus(task.status))),
    ("createdDate", JSON.String(Date.toISOString(task.createdDate))),
    ("modifiedDate", JSON.String(Date.toISOString(task.modifiedDate))),
  ]),
)

let encode = tasks => JSON.stringify(JSON.Array(tasks->Array.map(encodeTask)))

let decodeStatus = (value): option<Task.status> =>
  switch value {
  | "todo" => Some(Todo)
  | "in-progress" => Some(InProgress)
  | "done" => Some(Done)
  | _ => None
  }

let decodeDate = value => {
  let date = Date.fromString(value)

  // Require the stored UTC format so overflow dates cannot silently normalize.
  if Date.toJSON(date) == Some(value) {
    Some(date)
  } else {
    None
  }
}

let stringField = (fields, name) => fields->Dict.get(name)->Option.flatMap(JSON.Decode.string)

let decodeTask = (value): option<Task.t> =>
  switch value {
  | JSON.Object(fields) =>
    switch (
      stringField(fields, "id"),
      stringField(fields, "title"),
      stringField(fields, "description"),
      stringField(fields, "status")->Option.flatMap(decodeStatus),
      stringField(fields, "createdDate")->Option.flatMap(decodeDate),
      stringField(fields, "modifiedDate")->Option.flatMap(decodeDate),
    ) {
    | (
        Some(id),
        Some(title),
        Some(description),
        Some(status),
        Some(createdDate),
        Some(modifiedDate),
      ) =>
      Some({id, title, description, status, createdDate, modifiedDate})
    | _ => None
    }
  | _ => None
  }

let decode = json =>
  switch JSON.parseOrThrow(json) {
  | JSON.Array(items) =>
    let tasks = []
    let rec read = index =>
      switch items->Array.get(index) {
      | None => Some(tasks)
      | Some(item) =>
        switch decodeTask(item) {
        | None => None
        | Some(task) =>
          tasks->Array.push(task)
          read(index + 1)
        }
      }
    read(0)
  | _ => None
  | exception _ => None
  }
