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
  "creates a title-only card and contains a long title on a narrow board",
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
    await page
    ->Page.getByTestId("column-todo")
    ->Locator.getByTestId("task-card")
    ->Expect.Locator.expect
    ->Expect.Locator.toHaveText(title)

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
  }),
)

test(
  "shows a task description in relaxed style and resets the selection on reload",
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

    await page->Page.getByTestId("card-style-normal")->Locator.press("ArrowRight")
    await page
    ->Page.getByTestId("card-style-relaxed")
    ->Expect.Locator.expect
    ->Expect.Locator.toBeFocused
    await card
    ->Expect.Locator.expect
    ->Expect.Locator.toHaveText("Prepare releaseReview the change log")

    await page->Page.reload
    await card->Expect.Locator.expect->Expect.Locator.toHaveText("Prepare release")
  }),
)
