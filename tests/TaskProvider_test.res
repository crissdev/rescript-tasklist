open Vitest

let storageKey = "task-list.tasks.v1"
let storedTask = `{"id":"saved","title":"Saved task","description":"Already on the board","status":"todo","createdDate":"2026-01-02T03:04:05.000Z","modifiedDate":"2026-01-02T03:04:05.000Z"}`
let storedTasks = "[" ++ storedTask ++ "]"
let createdTask = `{"id":"one","title":"First task","description":"Details","status":"todo","createdDate":"2026-01-02T03:04:05.000Z","modifiedDate":"2026-01-02T03:04:05.000Z"}`
let create: TaskState.action = Create({
  id: "one",
  title: "First task",
  description: "Details",
  date: Date.fromString("2026-01-02T03:04:05.000Z"),
})

afterEach(() => {
  Mock.restoreAll()
  TestStorage.remove(storageKey)
})

module Consumer = {
  @react.component
  let make = (~actions, ~onResult) => {
    switch TaskContext.use() {
    | None => React.string("Missing provider")
    | Some({dispatch}) =>
      <button onClick={_ => actions->Array.forEach(action => onResult(dispatch(action)))}>
        {React.string("Dispatch tasks")}
      </button>
    }
  }
}

let renderBoard = () =>
  VitestBrowserReact.render(
    <TaskProvider>
      <App />
    </TaskProvider>,
  )

let renderBoardWithActions = (~actions, ~onResult) =>
  VitestBrowserReact.render(
    <TaskProvider>
      <App />
      <div>
        <Consumer actions onResult />
      </div>
    </TaskProvider>,
  )

let todoItems = locator =>
  locator
  ->Locator.getByRole(#region, ~options={name: "To Do", exact: true})
  ->Locator.getByRole(#listitem)

let dispatchTasks = locator =>
  locator->Locator.getByRole(#button, ~options={name: "Dispatch tasks", exact: true})->Locator.click

test("corrupt stored tasks leave the board empty on startup", async () => {
  TestStorage.write(storageKey, "[" ++ storedTask ++ ",null]")
  let {locator} = await renderBoard()
  await locator->Locator.getByRole(#listitem)->Expect.element->Expect.not->Expect.toBeInTheDocument
})

test("blocked browser storage leaves the board empty on startup", async () => {
  TestStorage.write(storageKey, storedTasks)
  TestStorage.blockAccess()
  let {locator} = await renderBoard()
  await locator->Locator.getByRole(#listitem)->Expect.element->Expect.not->Expect.toBeInTheDocument
})

test("stored tasks appear on the board on startup", async () => {
  TestStorage.write(storageKey, storedTasks)
  let {locator} = await renderBoard()
  await locator->todoItems->Expect.element->Expect.toHaveTextContent("Saved task")
})

test("dispatch saves only the task list, updates the board and returns Ok", async () => {
  TestStorage.write(storageKey, storedTasks)
  let results = []
  let {locator} = await renderBoardWithActions(~actions=[create], ~onResult=result =>
    results->Array.push(result)
  )
  await locator->dispatchTasks

  results->Expect.value->Expect.toEqual([Ok()])
  await locator->todoItems->Locator.nth(0)->Expect.element->Expect.toHaveTextContent("Saved task")
  await locator->todoItems->Locator.nth(1)->Expect.element->Expect.toHaveTextContent("First task")
  TestStorage.read(storageKey)
  ->Option.map(value => JSON.parseOrThrow(value))
  ->Expect.value
  ->Expect.toEqual(Some(JSON.parseOrThrow("[" ++ storedTask ++ "," ++ createdTask ++ "]")))
})

test("a failed write returns Error and keeps the board and storage intact", async () => {
  TestStorage.write(storageKey, storedTasks)
  TestStorage.failWrites()
  let results = []
  let {locator} = await renderBoardWithActions(~actions=[create], ~onResult=result =>
    results->Array.push(result)
  )
  await locator->dispatchTasks

  results->Expect.value->Expect.toEqual([Error(LocalStorage.WriteFailed)])
  await locator->todoItems->Expect.element->Expect.toHaveTextContent("Saved task")
  TestStorage.read(storageKey)->Expect.value->Expect.toEqual(Some(storedTasks))
})

test("dispatches before the next render build on the latest successful save", async () => {
  TestStorage.write(storageKey, storedTasks)
  let results = []
  let {locator} = await renderBoardWithActions(
    ~actions=[create, Delete("saved")],
    ~onResult=result => results->Array.push(result),
  )
  await locator->dispatchTasks

  results->Expect.value->Expect.toEqual([Ok(), Ok()])
  await locator->todoItems->Expect.element->Expect.toHaveTextContent("First task")
  TestStorage.read(storageKey)
  ->Option.map(value => JSON.parseOrThrow(value))
  ->Expect.value
  ->Expect.toEqual(Some(JSON.parseOrThrow("[" ++ createdTask ++ "]")))
})
