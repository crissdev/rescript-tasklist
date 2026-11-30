open Vitest

afterEach(() => TestStorage.remove("task-list.tasks.v1"))

let renderBoard = () =>
  VitestBrowserReact.render(
    <TaskProvider>
      <App />
    </TaskProvider>,
  )

let button = (locator, name) => locator->Locator.getByRole(#button, ~options={name, exact: true})
let newTask = locator => locator->button("New task")
let dialog = locator =>
  locator->Locator.getByRole(#dialog, ~options={name: "New task", exact: true, includeHidden: true})
let title = locator => locator->Locator.getByLabelText("Title", ~options={exact: true})
let description = locator => locator->Locator.getByLabelText("Description", ~options={exact: true})
let todoItems = locator =>
  locator
  ->Locator.getByRole(#region, ~options={name: "To Do", exact: true})
  ->Locator.getByRole(#listitem)

test("New task opens a blank dialog and focuses Title", async () => {
  let {locator} = await renderBoard()

  await locator->newTask->Locator.click

  let form = locator->dialog
  await form->Expect.element->Expect.toBeVisible
  await form->title->Expect.element->Expect.toHaveValue("")
  await form->title->Expect.element->Expect.toHaveFocus
  await form->description->Expect.element->Expect.toHaveValue("")
})

test("Create adds a task to To Do and resets the form", async () => {
  let {locator} = await renderBoard()
  let trigger = locator->newTask
  let form = locator->dialog

  await trigger->Locator.click
  await form->title->Locator.fill("Write the spec")
  await form->description->Locator.fill("Include the dialog")
  await form->button("Create")->Locator.click

  await form->Expect.element->Expect.not->Expect.toBeVisible
  await trigger->Expect.element->Expect.toHaveFocus
  await locator->todoItems->Expect.element->Expect.toHaveTextContent("Write the spec")

  await trigger->Locator.click
  await form->title->Expect.element->Expect.toHaveValue("")
  await form->description->Expect.element->Expect.toHaveValue("")
})

test("an empty title shows the form error without adding a task", async () => {
  let {locator} = await renderBoard()
  let form = locator->dialog

  await locator->newTask->Locator.click
  await form->button("Create")->Locator.click
  await form->Locator.getByRole(#paragraph)->Expect.element->Expect.toBeVisible
  await form->title->Expect.element->Expect.toHaveAccessibleDescription("Title is required")

  await form->button("Cancel")->Locator.click
  await locator->todoItems->Expect.element->Expect.not->Expect.toBeInTheDocument
})

[
  ("Cancel", form => form->button("Cancel")->Locator.click),
  ("Escape", _ => UserEvent.keyboard("{Escape}")),
]->Array.forEach(((method, dismiss)) => {
  test(method ++ " discards the draft without creating a task", async () => {
    let {locator} = await renderBoard()
    let trigger = locator->newTask
    let form = locator->dialog

    await trigger->Locator.click
    await form->title->Locator.fill("Draft task")
    await form->description->Locator.fill("Draft description")
    await dismiss(form)

    await form->Expect.element->Expect.not->Expect.toBeVisible
    await trigger->Expect.element->Expect.toHaveFocus
    await locator->todoItems->Expect.element->Expect.not->Expect.toBeInTheDocument

    await trigger->Locator.click
    await form->title->Expect.element->Expect.toHaveValue("")
    await form->description->Expect.element->Expect.toHaveValue("")
  })
})
