open Vitest

module Assert = {
  type t<'a>
  @module("vitest") external expect: 'a => t<'a> = "expect"
  @send external toEqual: (t<'a>, 'a) => unit = "toEqual"
}

let first: Task.t = {
  id: "task-1",
  title: "Plan \"release\"",
  description: "Draft\nReview",
  status: Todo,
  createdDate: Date.fromString("2026-01-02T03:04:05.123Z"),
  modifiedDate: Date.fromString("2026-02-04T05:06:07.456Z"),
}

let second: Task.t = {
  id: "task-2",
  title: "Write",
  description: "",
  status: InProgress,
  createdDate: Date.fromString("2026-02-05T05:06:07.789Z"),
  modifiedDate: Date.fromString("2026-02-06T05:06:07.012Z"),
}

let third: Task.t = {
  id: "task-3",
  title: "Publish",
  description: "Release notes",
  status: Done,
  createdDate: Date.fromString("2026-02-07T05:06:07.345Z"),
  modifiedDate: Date.fromString("2026-02-08T05:06:07.678Z"),
}

let firstJson = `{"id":"task-1","title":"Plan \\"release\\"","description":"Draft\\nReview","status":"todo","createdDate":"2026-01-02T03:04:05.123Z","modifiedDate":"2026-02-04T05:06:07.456Z"}`
let secondJson = `{"id":"task-2","title":"Write","description":"","status":"in-progress","createdDate":"2026-02-05T05:06:07.789Z","modifiedDate":"2026-02-06T05:06:07.012Z"}`
let thirdJson = `{"id":"task-3","title":"Publish","description":"Release notes","status":"done","createdDate":"2026-02-07T05:06:07.345Z","modifiedDate":"2026-02-08T05:06:07.678Z"}`
let expectedJson = "[" ++ firstJson ++ "," ++ secondJson ++ "," ++ thirdJson ++ "]"

test("encodes every task field and status using the stored JSON format", async () => {
  TaskCodec.encode([first, second, third])->Assert.expect->Assert.toEqual(expectedJson)
})

test("decodes all statuses and preserves task order and both dates", async () => {
  TaskCodec.decode(expectedJson)->Assert.expect->Assert.toEqual(Some([first, second, third]))
})

test("round-trips a task list", async () => {
  let restored = [first, second, third]->TaskCodec.encode->TaskCodec.decode
  restored->Assert.expect->Assert.toEqual(Some([first, second, third]))
})

test("decodes an empty list", async () => {
  TaskCodec.decode("[]")->Assert.expect->Assert.toEqual(Some([]))
})

let invalidInputs = [
  ("malformed JSON", "["),
  ("a non-array root", `{}`),
  ("a non-object entry", "[null]"),
  (
    "a missing field",
    `[{"id":"a","title":"Write","status":"todo","createdDate":"2026-01-02T03:04:05.123Z","modifiedDate":"2026-02-04T05:06:07.456Z"}]`,
  ),
  (
    "a field of the wrong type",
    `[{"id":"a","title":12,"description":"","status":"todo","createdDate":"2026-01-02T03:04:05.123Z","modifiedDate":"2026-02-04T05:06:07.456Z"}]`,
  ),
  (
    "an unknown status",
    `[{"id":"a","title":"Write","description":"","status":"archived","createdDate":"2026-01-02T03:04:05.123Z","modifiedDate":"2026-02-04T05:06:07.456Z"}]`,
  ),
  (
    "an unparseable creation date",
    `[{"id":"a","title":"Write","description":"","status":"todo","createdDate":"invalid","modifiedDate":"2026-02-04T05:06:07.456Z"}]`,
  ),
  (
    "an impossible modification date",
    `[{"id":"a","title":"Write","description":"","status":"todo","createdDate":"2026-01-02T03:04:05.123Z","modifiedDate":"2026-02-30T05:06:07.456Z"}]`,
  ),
  ("a mixed list with a valid task before an invalid entry", "[" ++ firstJson ++ ",null]"),
]

invalidInputs->Array.forEach(((name, json)) =>
  test("rejects " ++ name, async () => {
    TaskCodec.decode(json)->Assert.expect->Assert.toEqual(None)
  })
)
