open Vitest

module Assert = {
  type t<'a>
  @module("vitest") external expect: 'a => t<'a> = "expect"
  @send external toEqual: (t<'a>, 'a) => unit = "toEqual"
}

test("creates a todo task with the supplied id and dates", async () => {
  let date = Date.fromString("2026-01-02T03:04:05.000Z")
  let task = Task.create(~id="task-1", ~title="Plan", ~description="Write a plan", ~date)
  task
  ->Assert.expect
  ->Assert.toEqual({
    id: "task-1",
    title: "Plan",
    description: "Write a plan",
    createdDate: Date.fromString("2026-01-02T03:04:05.000Z"),
    status: Todo,
    modifiedDate: Date.fromString("2026-01-02T03:04:05.000Z"),
  })
})

test("updates editable fields and modified date, preserving id and creation date", async () => {
  let task: Task.t = {
    id: "task-1",
    title: "Original",
    description: "Original description",
    createdDate: Date.fromString("2026-01-02T03:04:05.000Z"),
    status: Todo,
    modifiedDate: Date.fromString("2026-01-03T03:04:05.000Z"),
  }
  task
  ->Task.update(
    ~title="Updated",
    ~description="Updated description",
    ~status=Done,
    ~date=Date.fromString("2026-02-04T05:06:07.000Z"),
  )
  ->Assert.expect
  ->Assert.toEqual({
    id: "task-1",
    title: "Updated",
    description: "Updated description",
    createdDate: Date.fromString("2026-01-02T03:04:05.000Z"),
    status: Done,
    modifiedDate: Date.fromString("2026-02-04T05:06:07.000Z"),
  })
})

test("labels each status", async () => {
  Task.statusLabel(Todo)->Assert.expect->Assert.toEqual("To Do")
  Task.statusLabel(InProgress)->Assert.expect->Assert.toEqual("In Progress")
  Task.statusLabel(Done)->Assert.expect->Assert.toEqual("Done")
})
