open Playwright

let createTask = async (page, ~title, ~description) => {
  await page->Page.getByTestId("new-task")->Locator.click
  let dialog = page->Page.getByRole(#dialog, ~options={name: "New task", exact: true})
  await dialog
  ->Locator.getByRole(#textbox, ~options={name: "Title", exact: true})
  ->Locator.fill(title)
  await dialog
  ->Locator.getByRole(#textbox, ~options={name: "Description", exact: true})
  ->Locator.fill(description)
  await dialog->Locator.getByRole(#button, ~options={name: "Create", exact: true})->Locator.click
  await dialog->Expect.Locator.expect->Expect.Locator.toBeHidden
}

let editDialog = page => page->Page.getByRole(#dialog, ~options={name: "Edit task", exact: true})
let title = dialog => dialog->Locator.getByRole(#textbox, ~options={name: "Title", exact: true})
let description = dialog =>
  dialog->Locator.getByRole(#textbox, ~options={name: "Description", exact: true})
let status = dialog => dialog->Locator.getByRole(#combobox, ~options={name: "Status", exact: true})
let save = dialog => dialog->Locator.getByRole(#button, ~options={name: "Save", exact: true})

test(
  "keeps the edited title and description after reload and persists the dates",
  withFixtures(async ({page}) => {
    await page->Page.goto("/")
    let clock = page->Page.clock
    await clock->Clock.setFixedTime("2026-01-02T03:04:05.000Z")
    await createTask(page, ~title="Write the spec", ~description="Outline the task")

    let card = page->Page.getByTestId("column-todo")->Locator.getByTestId("task-card")
    let dialog = page->editDialog
    await clock->Clock.setFixedTime("2026-01-03T04:05:06.000Z")
    await card->Locator.click
    await dialog->title->Locator.fill("Review the spec")
    await dialog->description->Locator.fill("Check the examples")
    await dialog->save->Locator.click

    await dialog->Expect.Locator.expect->Expect.Locator.toBeHidden
    await card->Expect.Locator.expect->Expect.Locator.toHaveText("Review the spec")
    let datesSaved = await page->Page.evaluateBool(`
      (() => {
        const [task] = JSON.parse(localStorage.getItem("task-list.tasks.v1"));
        return task.createdDate === "2026-01-02T03:04:05.000Z" &&
          task.modifiedDate === "2026-01-03T04:05:06.000Z";
      })()
    `)
    datesSaved->Expect.bool->Expect.toBe(true)

    await page->Page.reload
    await card->Locator.click
    await dialog->title->Expect.Locator.expect->Expect.Locator.toHaveValue("Review the spec")
    await dialog
    ->description
    ->Expect.Locator.expect
    ->Expect.Locator.toHaveValue("Check the examples")
  }),
)

test(
  "moves a task with the keyboard, restores focus, and keeps the new column after reload",
  withFixtures(async ({page}) => {
    await page->Page.goto("/")
    await createTask(page, ~title="Write the spec", ~description="Outline the task")

    let card = page->Page.getByTestId("column-todo")->Locator.getByTestId("task-card")
    let dialog = page->editDialog
    let keyboard = page->Page.keyboard

    await page->Page.getByTestId("new-task")->Expect.Locator.expect->Expect.Locator.toBeFocused
    await keyboard->Keyboard.press("Tab")
    await page->Page.getByTestId("board-columns")->Expect.Locator.expect->Expect.Locator.toBeFocused
    await keyboard->Keyboard.press("Tab")
    await card->Expect.Locator.expect->Expect.Locator.toBeFocused
    await keyboard->Keyboard.press("Enter")
    await dialog->title->Expect.Locator.expect->Expect.Locator.toBeFocused

    await keyboard->Keyboard.press("Tab")
    await dialog->description->Expect.Locator.expect->Expect.Locator.toBeFocused
    await keyboard->Keyboard.press("Tab")
    await dialog->status->Expect.Locator.expect->Expect.Locator.toBeFocused
    await keyboard->Keyboard.press("i")
    await dialog->status->Expect.Locator.expect->Expect.Locator.toHaveValue("in-progress")
    await keyboard->Keyboard.press("Tab")
    await dialog
    ->Locator.getByRole(#button, ~options={name: "Delete", exact: true})
    ->Expect.Locator.expect
    ->Expect.Locator.toBeFocused
    await keyboard->Keyboard.press("Tab")
    await keyboard->Keyboard.press("Tab")
    await dialog->save->Expect.Locator.expect->Expect.Locator.toBeFocused
    await keyboard->Keyboard.press("Space")

    await dialog->Expect.Locator.expect->Expect.Locator.toBeHidden
    await card->Expect.Locator.expect->Expect.Locator.toHaveCount(0)
    let movedCard = page->Page.getByTestId("column-in-progress")->Locator.getByTestId("task-card")
    await movedCard->Expect.Locator.expect->Expect.Locator.toHaveText("Write the spec")
    await movedCard->Expect.Locator.expect->Expect.Locator.toBeFocused
    await keyboard->Keyboard.press("Space")
    await dialog->title->Expect.Locator.expect->Expect.Locator.toBeFocused

    await page->Page.reload
    await movedCard->Expect.Locator.expect->Expect.Locator.toHaveText("Write the spec")
    await card->Expect.Locator.expect->Expect.Locator.toHaveCount(0)
  }),
)

test(
  "keeps a confirmed deletion after reload",
  withFixtures(async ({page}) => {
    await page->Page.goto("/")
    await createTask(page, ~title="Write the spec", ~description="Outline the task")

    let card = page->Page.getByTestId("task-card")
    let editor = page->editDialog
    let confirmation = page->Page.getByRole(#dialog, ~options={name: "Delete task?", exact: true})
    await page->Page.reload
    await card->Expect.Locator.expect->Expect.Locator.toHaveText("Write the spec")
    await card->Locator.click
    await editor->Locator.getByRole(#button, ~options={name: "Delete", exact: true})->Locator.click
    await confirmation
    ->Locator.getByRole(#button, ~options={name: "Delete", exact: true})
    ->Locator.click

    await confirmation->Expect.Locator.expect->Expect.Locator.toBeHidden
    await editor->Expect.Locator.expect->Expect.Locator.toBeHidden
    await card->Expect.Locator.expect->Expect.Locator.toHaveCount(0)
    let newTask = page->Page.getByTestId("new-task")
    await newTask->Expect.Locator.expect->Expect.Locator.toBeFocused

    await page->Page.reload
    await newTask->Expect.Locator.expect->Expect.Locator.toBeVisible
    await card->Expect.Locator.expect->Expect.Locator.toHaveCount(0)
  }),
)
