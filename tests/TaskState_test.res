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

test("create appends a todo task with the supplied dates", async () => {
  let state: TaskState.t = {tasks: [task("existing")]}
  let result = TaskState.reducer(
    state,
    Create({id: "new", title: "Plan", description: "Write", date: modified}),
  )
  result.tasks
  ->Assert.expect
  ->Assert.toEqual([
    task("existing"),
    {
      id: "new",
      title: "Plan",
      description: "Write",
      status: Todo,
      createdDate: modified,
      modifiedDate: modified,
    },
  ])
  state.tasks->Assert.expect->Assert.toEqual([task("existing")])
})

test("update changes only the matching task and preserves its creation date", async () => {
  let state: TaskState.t = {tasks: [task("a"), task("b")]}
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
    task("b"),
  ])
  state.tasks->Assert.expect->Assert.toEqual([task("a"), task("b")])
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
