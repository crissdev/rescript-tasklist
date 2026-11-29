open Vitest

module Assert = {
  type t<'a>
  @module("vitest") external expect: 'a => t<'a> = "expect"
  @send external toEqual: (t<'a>, 'a) => unit = "toEqual"
}

let task = (id, status): Task.t => {
  let date = Date.fromString("2026-01-02T03:04:05.000Z")
  {id, title: id, description: "", createdDate: date, status, modifiedDate: date}
}

test("the default board has a name and ordered status columns", async () => {
  Board.name(Board.default)->Assert.expect->Assert.toEqual("Task Board")
  Board.columns(Board.default)
  ->Array.map(Task.statusLabel)
  ->Assert.expect
  ->Assert.toEqual(["To Do", "In Progress", "Done"])
})

test("groups tasks by column while preserving their order", async () => {
  let tasks = [task("a", Todo), task("b", Done), task("c", InProgress), task("d", Todo)]
  Board.tasksForColumn(Todo, tasks)
  ->Array.map(task => task.id)
  ->Assert.expect
  ->Assert.toEqual(["a", "d"])
  Board.tasksForColumn(InProgress, tasks)
  ->Array.map(task => task.id)
  ->Assert.expect
  ->Assert.toEqual(["c"])
  Board.tasksForColumn(Done, tasks)
  ->Array.map(task => task.id)
  ->Assert.expect
  ->Assert.toEqual(["b"])
  Board.tasksForColumn(Done, [task("a", Todo)])->Assert.expect->Assert.toEqual([])
})
