open Vitest

let cardStyleStorageKey = "task-list.card-style.v1"

afterEach(() => {
  Mock.restoreAll()
  TestStorage.remove(cardStyleStorageKey)
})

let task = (id, title, status, ~description=""): Task.t => {
  let date = Date.fromString("2026-01-02T03:04:05.000Z")
  {id, title, description, createdDate: date, status, modifiedDate: date}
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
  await locator->Locator.getByRole(#link)->Expect.element->Expect.not->Expect.toBeInTheDocument
})

test("places tasks from app state in their matching columns", async () => {
  let state: TaskState.t = {
    tasks: [task("1", "Plan", Todo), task("2", "Build", InProgress), task("3", "Ship", Done)],
  }
  let value: TaskContext.value = {state, dispatch: _ => Ok()}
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

test("switches every column between normal and relaxed cards with the keyboard", async () => {
  let state: TaskState.t = {
    tasks: [
      task("1", "Plan", Todo, ~description="Write the brief"),
      task("2", "Build", InProgress, ~description="Implement the plan"),
      task("3", "Ship", Done, ~description="Publish the release"),
    ],
  }
  let value: TaskContext.value = {state, dispatch: _ => Ok()}
  let {locator} = await VitestBrowserReact.render(
    <TaskContext.Provider value={Some(value)}>
      <App />
    </TaskContext.Provider>,
  )
  let group = locator->Locator.getByRole(#radiogroup, ~options={name: "Card style", exact: true})
  let normal = group->Locator.getByRole(#radio, ~options={name: "Normal", exact: true})
  let relaxed = group->Locator.getByRole(#radio, ~options={name: "Relaxed", exact: true})
  let cards = locator->Locator.getByRole(#listitem)
  let description = (index, text) =>
    cards->Locator.nth(index)->Locator.getByText(text, ~options={exact: true})

  await normal->Expect.element->Expect.toBeChecked
  await relaxed->Expect.element->Expect.not->Expect.toBeChecked
  await cards->Locator.nth(0)->Expect.element->Expect.toHaveTextContent("Plan")
  await cards->Locator.nth(1)->Expect.element->Expect.toHaveTextContent("Build")
  await cards->Locator.nth(2)->Expect.element->Expect.toHaveTextContent("Ship")

  await UserEvent.keyboard("{Tab}")
  await locator
  ->Locator.getByRole(#button, ~options={name: "Dark theme", exact: true})
  ->Expect.element
  ->Expect.toHaveFocus
  await UserEvent.keyboard("{Tab}")
  await normal->Expect.element->Expect.toHaveFocus
  await UserEvent.keyboard("{ArrowRight}")
  await relaxed->Expect.element->Expect.toHaveFocus
  await relaxed->Expect.element->Expect.toBeChecked
  await normal->Expect.element->Expect.not->Expect.toBeChecked
  await description(0, "Write the brief")->Expect.element->Expect.toBeVisible
  await description(1, "Implement the plan")->Expect.element->Expect.toBeVisible
  await description(2, "Publish the release")->Expect.element->Expect.toBeVisible

  await UserEvent.keyboard("{ArrowLeft}")
  await normal->Expect.element->Expect.toBeChecked
  await relaxed->Expect.element->Expect.not->Expect.toBeChecked
  await cards->Locator.nth(0)->Expect.element->Expect.toHaveTextContent("Plan")
  await cards->Locator.nth(1)->Expect.element->Expect.toHaveTextContent("Build")
  await cards->Locator.nth(2)->Expect.element->Expect.toHaveTextContent("Ship")
  await description(0, "Write the brief")->Expect.element->Expect.not->Expect.toBeInTheDocument
  await description(1, "Implement the plan")->Expect.element->Expect.not->Expect.toBeInTheDocument
  await description(2, "Publish the release")->Expect.element->Expect.not->Expect.toBeInTheDocument
})

test("defaults to Normal when the saved card style is invalid", async () => {
  TestStorage.write(cardStyleStorageKey, "compact")
  let {locator} = await VitestBrowserReact.render(
    <TaskProvider>
      <App />
    </TaskProvider>,
  )
  await locator
  ->Locator.getByRole(#radio, ~options={name: "Normal", exact: true})
  ->Expect.element
  ->Expect.toBeChecked
})

test("the card style switch works when browser storage is blocked", async () => {
  TestStorage.blockAccess()
  let {locator} = await VitestBrowserReact.render(
    <TaskProvider>
      <App />
    </TaskProvider>,
  )
  let normal = locator->Locator.getByRole(#radio, ~options={name: "Normal", exact: true})
  let relaxed = locator->Locator.getByRole(#radio, ~options={name: "Relaxed", exact: true})
  await normal->Expect.element->Expect.toBeChecked
  await UserEvent.keyboard("{Tab}{Tab}")
  await normal->Expect.element->Expect.toHaveFocus
  await UserEvent.keyboard("{ArrowRight}")
  await relaxed->Expect.element->Expect.toBeChecked
})
