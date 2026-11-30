open Vitest

let storageKey = "task-list.tasks.v1"
let storedTask = `[{"id":"task-1","title":"Write the spec","description":"Describe the dialog","status":"todo","createdDate":"2026-01-02T03:04:05.000Z","modifiedDate":"2026-01-02T03:04:05.000Z"}]`

afterEach(() => {
  Mock.restoreAll()
  TestStorage.remove(storageKey)
})

let renderBoard = () => {
  TestStorage.write(storageKey, storedTask)
  VitestBrowserReact.render(
    <TaskProvider>
      <App />
    </TaskProvider>,
  )
}

let column = (locator, name) => locator->Locator.getByRole(#region, ~options={name, exact: true})
let button = (locator, name) => locator->Locator.getByRole(#button, ~options={name, exact: true})
let dialog = locator =>
  locator->Locator.getByRole(
    #dialog,
    ~options={name: "Edit task", exact: true, includeHidden: true},
  )
let title = locator => locator->Locator.getByLabelText("Title", ~options={exact: true})
let description = locator => locator->Locator.getByLabelText("Description", ~options={exact: true})
let status = locator =>
  locator->Locator.getByRole(#combobox, ~options={name: "Status", exact: true})

test("clicking a card opens the editor with the saved values", async () => {
  let {locator} = await renderBoard()
  let form = locator->dialog

  await locator->column("To Do")->button("Write the spec")->Locator.click

  await form->Expect.element->Expect.toBeVisible
  await form->title->Expect.element->Expect.toHaveFocus
  await form->title->Expect.element->Expect.toHaveValue("Write the spec")
  await form->description->Expect.element->Expect.toHaveValue("Describe the dialog")
  await form->status->Expect.element->Expect.toHaveDisplayValue("To Do")
})

test("saving a new title updates the card and returns focus", async () => {
  let {locator} = await renderBoard()
  let todo = locator->column("To Do")
  let form = locator->dialog

  await todo->button("Write the spec")->Locator.click
  await form->title->Locator.fill("Review the spec")
  await form->button("Save")->Locator.click

  await form->Expect.element->Expect.not->Expect.toBeVisible
  await todo->button("Write the spec")->Expect.element->Expect.not->Expect.toBeInTheDocument
  await todo->button("Review the spec")->Expect.element->Expect.toHaveFocus
})

test("saving a new status moves the card and returns focus to its new column", async () => {
  let {locator} = await renderBoard()
  let card = locator->column("To Do")->button("Write the spec")
  let form = locator->dialog

  await card->Locator.click
  await UserEvent.selectOptions(form->status, "Done")
  await form->button("Save")->Locator.click

  await card->Expect.element->Expect.not->Expect.toBeInTheDocument
  await locator->column("Done")->button("Write the spec")->Expect.element->Expect.toHaveFocus
})

[
  ("Cancel", form => form->button("Cancel")->Locator.click),
  ("Escape", _ => UserEvent.keyboard("{Escape}")),
]->Array.forEach(((method, dismiss)) => {
  test(method ++ " discards edits and returns focus to the card", async () => {
    let {locator} = await renderBoard()
    let card = locator->column("To Do")->button("Write the spec")
    let form = locator->dialog

    await card->Locator.click
    await form->title->Locator.fill("Draft title")
    await form->description->Locator.fill("Draft description")
    await UserEvent.selectOptions(form->status, "Done")
    await dismiss(form)

    await form->Expect.element->Expect.not->Expect.toBeVisible
    await card->Expect.element->Expect.toHaveFocus
    TestStorage.read(storageKey)->Expect.value->Expect.toEqual(Some(storedTask))

    await card->Locator.click
    await form->title->Expect.element->Expect.toHaveValue("Write the spec")
    await form->description->Expect.element->Expect.toHaveValue("Describe the dialog")
    await form->status->Expect.element->Expect.toHaveDisplayValue("To Do")
  })
})

test("a blank title keeps the editor open without changing the task", async () => {
  let {locator} = await renderBoard()
  let form = locator->dialog

  await locator->column("To Do")->button("Write the spec")->Locator.click
  await form->title->Locator.fill(" ")
  await form->button("Save")->Locator.click

  await form->Expect.element->Expect.toBeVisible
  await form->title->Expect.element->Expect.toHaveAccessibleDescription("Title is required")
  TestStorage.read(storageKey)->Expect.value->Expect.toEqual(Some(storedTask))
})

test("a failed write keeps the draft open and the stored task unchanged", async () => {
  let {locator} = await renderBoard()
  let form = locator->dialog
  TestStorage.failWrites()

  await locator->column("To Do")->button("Write the spec")->Locator.click
  await form->title->Locator.fill("Review the spec")
  await form->description->Locator.fill("Check the examples")
  await UserEvent.selectOptions(form->status, "Done")
  await form->button("Save")->Locator.click

  await form->Expect.element->Expect.toBeVisible
  await form->title->Expect.element->Expect.toHaveValue("Review the spec")
  await form->description->Expect.element->Expect.toHaveValue("Check the examples")
  await form->status->Expect.element->Expect.toHaveDisplayValue("Done")
  TestStorage.read(storageKey)->Expect.value->Expect.toEqual(Some(storedTask))
})

let deleteDialog = locator =>
  locator->Locator.getByRole(
    #dialog,
    ~options={name: "Delete task?", exact: true, includeHidden: true},
  )

[
  ("Cancel", confirmation => confirmation->button("Cancel")->Locator.click),
  ("Escape", _ => UserEvent.keyboard("{Escape}")),
]->Array.forEach(((method, dismiss)) => {
  test(method ++ " returns to the editor with the draft and task intact", async () => {
    let {locator} = await renderBoard()
    let card = locator->column("To Do")->button("Write the spec")
    let form = locator->dialog
    let trigger = form->button("Delete")
    let confirmation = locator->deleteDialog

    await card->Locator.click
    await form->title->Locator.fill("Draft title")
    await form->description->Locator.fill("Draft description")
    await UserEvent.selectOptions(form->status, "Done")
    await trigger->Locator.click
    await confirmation->button("Cancel")->Expect.element->Expect.toHaveFocus
    await dismiss(confirmation)

    await confirmation->Expect.element->Expect.not->Expect.toBeVisible
    await form->Expect.element->Expect.toBeVisible
    await trigger->Expect.element->Expect.toHaveFocus
    await form->title->Expect.element->Expect.toHaveValue("Draft title")
    await form->description->Expect.element->Expect.toHaveValue("Draft description")
    await form->status->Expect.element->Expect.toHaveDisplayValue("Done")
    TestStorage.read(storageKey)->Expect.value->Expect.toEqual(Some(storedTask))
  })
})

test("confirming deletion closes both dialogs and focuses New task", async () => {
  let {locator} = await renderBoard()
  let card = locator->column("To Do")->button("Write the spec")
  let form = locator->dialog
  let confirmation = locator->deleteDialog

  await card->Locator.click
  await form->title->Locator.fill("Draft title")
  await form->button("Delete")->Locator.click

  await confirmation->Expect.element->Expect.toBeVisible
  await confirmation
  ->Locator.getByRole(#paragraph)
  ->Expect.element
  ->Expect.toHaveTextContent(
    "“Write the spec” will be removed from the board. This can't be undone.",
  )
  await confirmation->button("Delete")->Locator.click

  await confirmation->Expect.element->Expect.not->Expect.toBeVisible
  await form->Expect.element->Expect.not->Expect.toBeVisible
  await card->Expect.element->Expect.not->Expect.toBeInTheDocument
  await locator->button("New task")->Expect.element->Expect.toHaveFocus
  TestStorage.read(storageKey)->Expect.value->Expect.toEqual(Some("[]"))
})
