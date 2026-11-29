open Vitest

let task = (id, title, status): Task.t => {
  let date = Date.fromString("2026-01-02T03:04:05.000Z")
  {id, title, description: "", createdDate: date, status, modifiedDate: date}
}

test("shows the board heading and ordered columns in a focusable region", async () => {
  let {locator} = await VitestBrowserReact.render(
    <TaskProvider>
      <App />
    </TaskProvider>,
  )
  await locator
  ->Locator.getByRole(#heading, ~options={name: "Task Board", level: 1, exact: true})
  ->Expect.element
  ->Expect.toBeVisible
  let board = locator->Locator.getByRole(#region, ~options={name: "Task Board", exact: true})
  await board->Expect.element->Expect.toHaveAttribute("tabindex", "0")
  let headings = board->Locator.getByRole(#heading, ~options={level: 2})
  await headings->Locator.nth(0)->Expect.element->Expect.toHaveTextContent("To Do")
  await headings->Locator.nth(1)->Expect.element->Expect.toHaveTextContent("In Progress")
  await headings->Locator.nth(2)->Expect.element->Expect.toHaveTextContent("Done")
  await headings->Locator.nth(3)->Expect.element->Expect.not->Expect.toBeInTheDocument
  await locator->Locator.getByRole(#img)->Expect.element->Expect.not->Expect.toBeInTheDocument
  await locator->Locator.getByRole(#button)->Expect.element->Expect.not->Expect.toBeInTheDocument
  await locator->Locator.getByRole(#link)->Expect.element->Expect.not->Expect.toBeInTheDocument
})

test("places tasks from app state in their matching columns", async () => {
  let state: TaskState.t = {
    tasks: [task("1", "Plan", Todo), task("2", "Build", InProgress), task("3", "Ship", Done)],
  }
  let value: TaskContext.value = {state, dispatch: _ => ()}
  let {locator} = await VitestBrowserReact.render(
    <TaskContext.Provider value={Some(value)}>
      <App />
    </TaskContext.Provider>,
  )
  await locator
  ->Locator.getByRole(#region, ~options={name: "To Do", exact: true})
  ->Locator.getByRole(#listitem)
  ->Expect.element
  ->Expect.toHaveTextContent("Plan")
  await locator
  ->Locator.getByRole(#region, ~options={name: "In Progress", exact: true})
  ->Locator.getByRole(#listitem)
  ->Expect.element
  ->Expect.toHaveTextContent("Build")
  await locator
  ->Locator.getByRole(#region, ~options={name: "Done", exact: true})
  ->Locator.getByRole(#listitem)
  ->Expect.element
  ->Expect.toHaveTextContent("Ship")
})
