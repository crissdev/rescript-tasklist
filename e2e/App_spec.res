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
