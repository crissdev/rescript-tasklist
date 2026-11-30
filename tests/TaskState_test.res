open Vitest

module Assert = {
  type t<'a>
  @module("vitest") external expect: 'a => t<'a> = "expect"
  @send external toEqual: (t<'a>, 'a) => unit = "toEqual"
  @send external toBe: (t<'a>, 'a) => unit = "toBe"
}

let created = Date.fromString("2026-01-02T03:04:05.000Z")
let modified = Date.fromString("2026-02-04T05:06:07.000Z")
let task = (id): Task.t => {
  id,
  title: "Original",
  description: "Details",
  status: Todo,
  createdDate: created,
  modifiedDate: created,
}

test("create prepends a todo task with the supplied dates", async () => {
  let state: TaskState.t = {tasks: [task("existing")]}
  let result = TaskState.reducer(
    state,
    Create({id: "new", title: "Plan", description: "Write", date: modified}),
  )
  result.tasks
  ->Assert.expect
  ->Assert.toEqual([
    {
      id: "new",
      title: "Plan",
      description: "Write",
      status: Todo,
      createdDate: modified,
      modifiedDate: modified,
    },
    task("existing"),
  ])
  state.tasks->Assert.expect->Assert.toEqual([task("existing")])
})

test("a status change prepends the edited task to its destination column", async () => {
  let done = {...task("done-first"), status: Done}
  let state: TaskState.t = {tasks: [done, task("a"), task("b")]}
  let result = TaskState.reducer(
    state,
    Update({id: "a", title: "Updated", description: "New", status: Done, date: modified}),
  )
  result.tasks
  ->Assert.expect
  ->Assert.toEqual([
    {
      id: "a",
      title: "Updated",
      description: "New",
      status: Done,
      createdDate: created,
      modifiedDate: modified,
    },
    done,
    task("b"),
  ])
  state.tasks->Assert.expect->Assert.toEqual([done, task("a"), task("b")])
})

test("delete removes only the matching task", async () => {
  let state: TaskState.t = {tasks: [task("a"), task("b")]}
  TaskState.reducer(state, Delete("a")).tasks->Assert.expect->Assert.toEqual([task("b")])
  state.tasks->Assert.expect->Assert.toEqual([task("a"), task("b")])
})

test("unknown ids leave state unchanged", async () => {
  let state: TaskState.t = {tasks: [task("a")]}
  TaskState.reducer(
    state,
    Update({id: "missing", title: "Updated", description: "New", status: Done, date: modified}),
  )
  ->Assert.expect
  ->Assert.toBe(state)
  TaskState.reducer(state, Delete("missing"))->Assert.expect->Assert.toBe(state)
})

test("an edit with the same status keeps the card in place", async () => {
  let state: TaskState.t = {tasks: [task("a"), task("b"), task("c")]}
  let result = TaskState.reducer(
    state,
    Update({id: "b", title: "Revised", description: "", status: Todo, date: modified}),
  )
  result.tasks
  ->Assert.expect
  ->Assert.toEqual([
    task("a"),
    {...task("b"), title: "Revised", description: "", modifiedDate: modified},
    task("c"),
  ])
})

test(
  "reordering in one column keeps the original task and the order of other columns",
  async () => {
    let first = task("first")
    let last = task("last")
    let done = {...task("done-first"), status: Done}
    let state: TaskState.t = {tasks: [first, done, task("middle"), last]}
    let result = TaskState.reducer(
      state,
      Move({id: "last", status: Todo, placement: Before("first"), date: modified}),
    )

    result.tasks->Assert.expect->Assert.toEqual([last, first, done, task("middle")])
    result.tasks->Array.get(0)->Assert.expect->Assert.toBe(Some(last))
    state.tasks->Assert.expect->Assert.toEqual([first, done, task("middle"), last])
  },
)

test("a cross-column move inserts after the target and updates the modified date", async () => {
  let first = {...task("first"), status: Done}
  let last = {...task("last"), status: Done}
  let state: TaskState.t = {tasks: [first, task("moved"), task("pending"), last]}
  let result = TaskState.reducer(
    state,
    Move({id: "moved", status: Done, placement: After("first"), date: modified}),
  )

  result.tasks
  ->Assert.expect
  ->Assert.toEqual([
    first,
    task("pending"),
    {...task("moved"), status: Done, modifiedDate: modified},
    last,
  ])
})

test("equivalent positions and missing or stale targets leave state unchanged", async () => {
  let state: TaskState.t = {
    tasks: [task("first"), {...task("done"), status: Done}, task("last")],
  }
  let cases: array<(string, Task.status, TaskState.placement)> = [
    ("first", Todo, Before("first")),
    ("first", Todo, After("first")),
    ("first", Todo, Before("last")),
    ("last", Todo, After("first")),
    ("last", Todo, Append),
    ("last", Todo, Before("done")),
    ("last", Done, After("missing")),
    ("missing", Todo, Append),
  ]
  cases->Array.forEach(((id, status, placement)) =>
    TaskState.reducer(state, Move({id, status, placement, date: modified}))
    ->Assert.expect
    ->Assert.toBe(state)
  )
})
