open Playwright

test(
  "loads the empty board",
  withFixtures(async ({page}) => {
    await page->Page.goto("/")
    await page
    ->Page.getByTestId("board-heading")
    ->Expect.Locator.expect
    ->Expect.Locator.toHaveText("Task Board")
    await page
    ->Page.getByTestId("column-todo")
    ->Expect.Locator.expect
    ->Expect.Locator.toHaveText("To DoNo tasks")
    await page
    ->Page.getByTestId("column-in-progress")
    ->Expect.Locator.expect
    ->Expect.Locator.toHaveText("In ProgressNo tasks")
    await page
    ->Page.getByTestId("column-done")
    ->Expect.Locator.expect
    ->Expect.Locator.toHaveText("DoneNo tasks")
  }),
)

test(
  "keyboard scrolls the board on a narrow screen",
  withFixtures(async ({page}) => {
    await page->Page.setViewportSize({width: 320, height: 700})
    await page->Page.goto("/")
    let board = page->Page.getByTestId("board-columns")
    let done = page->Page.getByTestId("column-done")
    await done->Expect.Locator.expect->Expect.Locator.not->Expect.Locator.toBeInViewport
    await board->Locator.focus
    for _ in 1 to 30 {
      await board->Locator.press("ArrowRight")
    }
    await done->Expect.Locator.expect->Expect.Locator.toBeInViewport
    let pageOverflows = await page->Page.evaluateBool(
      "document.documentElement.scrollWidth > document.documentElement.clientWidth",
    )
    pageOverflows->Expect.bool->Expect.toBe(false)
  }),
)

test(
  "keeps a new title-only card in To Do after reload on a narrow board",
  withFixtures(async ({page}) => {
    let title = "LongUnbrokenTaskTitle"->String.repeat(10)
    await page->Page.setViewportSize({width: 320, height: 700})
    await page->Page.goto("/")
    let trigger = page->Page.getByTestId("new-task")
    await trigger->Locator.click

    let dialog = page->Page.getByRole(#dialog, ~options={name: "New task", exact: true})
    await dialog
    ->Locator.getByRole(#textbox, ~options={name: "Title", exact: true})
    ->Locator.fill(title)
    await dialog
    ->Locator.getByRole(#textbox, ~options={name: "Description", exact: true})
    ->Locator.fill("Summarize the latest changes")
    await dialog->Locator.getByRole(#button, ~options={name: "Create", exact: true})->Locator.click

    await dialog->Expect.Locator.expect->Expect.Locator.toBeHidden
    let card = page->Page.getByTestId("column-todo")->Locator.getByTestId("task-card")
    await card->Expect.Locator.expect->Expect.Locator.toHaveText(title)

    let titleFits = await page->Page.evaluateBool(`
      (() => {
        const column = document.querySelector('[data-testid="column-todo"]');
        const card = column.querySelector('[data-testid="task-card"]');
        const title = card.firstElementChild;
        const lineHeight = parseFloat(getComputedStyle(title).lineHeight);
        return column.scrollWidth === column.clientWidth &&
          title.scrollWidth === title.clientWidth &&
          title.clientHeight === 2 * lineHeight &&
          title.scrollHeight > title.clientHeight;
      })()
    `)
    titleFits->Expect.bool->Expect.toBe(true)

    await page->Page.reload
    await card->Expect.Locator.expect->Expect.Locator.toHaveText(title)
  }),
)

test(
  "restores both card styles after reload",
  withFixtures(async ({page}) => {
    await page->Page.goto("/")
    await page->Page.getByTestId("new-task")->Locator.click

    let dialog = page->Page.getByRole(#dialog, ~options={name: "New task", exact: true})
    await dialog
    ->Locator.getByRole(#textbox, ~options={name: "Title", exact: true})
    ->Locator.fill("Prepare release")
    await dialog
    ->Locator.getByRole(#textbox, ~options={name: "Description", exact: true})
    ->Locator.fill("Review the change log")
    await dialog->Locator.getByRole(#button, ~options={name: "Create", exact: true})->Locator.click

    let card = page->Page.getByTestId("task-card")
    await card->Expect.Locator.expect->Expect.Locator.toHaveText("Prepare release")

    let normal = page->Page.getByTestId("card-style-normal")
    let relaxed = page->Page.getByTestId("card-style-relaxed")
    await normal->Expect.Locator.expect->Expect.Locator.toBeChecked
    await normal->Locator.press("ArrowRight")
    await relaxed->Expect.Locator.expect->Expect.Locator.toBeFocused
    await card
    ->Expect.Locator.expect
    ->Expect.Locator.toHaveText("Prepare releaseReview the change log")

    await page->Page.reload
    await relaxed->Expect.Locator.expect->Expect.Locator.toBeChecked
    await card
    ->Expect.Locator.expect
    ->Expect.Locator.toHaveText("Prepare releaseReview the change log")

    await relaxed->Locator.press("ArrowLeft")
    await card->Expect.Locator.expect->Expect.Locator.toHaveText("Prepare release")
    await page->Page.reload
    await normal->Expect.Locator.expect->Expect.Locator.toBeChecked
    await card->Expect.Locator.expect->Expect.Locator.toHaveText("Prepare release")
  }),
)

test(
  "dragging between columns highlights the target and saves the move",
  withFixtures(async ({page}) => {
    await page->Page.goto("/")
    let clock = page->Page.clock
    await clock->Clock.setFixedTime("2026-01-02T03:04:05.000Z")
    await page->Page.getByTestId("new-task")->Locator.click
    let dialog = page->Page.getByRole(#dialog, ~options={name: "New task", exact: true})
    await dialog
    ->Locator.getByRole(#textbox, ~options={name: "Title", exact: true})
    ->Locator.fill("Prepare release")
    await dialog->Locator.getByRole(#button, ~options={name: "Create", exact: true})->Locator.click

    let todo = page->Page.getByTestId("column-todo")
    let inProgress = page->Page.getByTestId("column-in-progress")
    let done = page->Page.getByTestId("column-done")
    let card = todo->Locator.getByTestId("task-card")
    await clock->Clock.setFixedTime("2026-01-03T04:05:06.000Z")

    await card->Locator.dragTo(todo)
    await card->Expect.Locator.expect->Expect.Locator.toHaveText("Prepare release")
    let unchanged = await page->Page.evaluateBool(`
      (() => {
        const [task] = JSON.parse(localStorage.getItem("task-list.tasks.v1"));
        return task.status === "todo" && task.modifiedDate === "2026-01-02T03:04:05.000Z";
      })()
    `)
    unchanged->Expect.bool->Expect.toBe(true)

    let mouse = page->Page.mouse
    await card->Locator.hover
    await mouse->Mouse.down
    await inProgress->Locator.hover
    await inProgress->Locator.hover
    await inProgress->Expect.Locator.expect->Expect.Locator.toHaveCSS("outline-style", "dashed")
    await card->Expect.Locator.expect->Expect.Locator.toHaveCSS("opacity", "0.5")
    await done->Locator.hover
    await done->Locator.hover
    await done->Expect.Locator.expect->Expect.Locator.toHaveCSS("outline-style", "dashed")
    await inProgress->Expect.Locator.expect->Expect.Locator.toHaveCSS("outline-style", "none")
    await mouse->Mouse.up

    await card->Expect.Locator.expect->Expect.Locator.toHaveCount(0)
    let movedCard = done->Locator.getByTestId("task-card")
    await movedCard->Expect.Locator.expect->Expect.Locator.toHaveText("Prepare release")
    await movedCard->Expect.Locator.expect->Expect.Locator.toHaveCSS("opacity", "1")
    await done->Expect.Locator.expect->Expect.Locator.toHaveCSS("outline-style", "none")
    let dateUpdated = await page->Page.evaluateBool(`
      (() => {
        const [task] = JSON.parse(localStorage.getItem("task-list.tasks.v1"));
        return task.createdDate === "2026-01-02T03:04:05.000Z" &&
          task.modifiedDate === "2026-01-03T04:05:06.000Z";
      })()
    `)
    dateUpdated->Expect.bool->Expect.toBe(true)

    await page->Page.reload
    await movedCard->Expect.Locator.expect->Expect.Locator.toHaveText("Prepare release")
  }),
)
