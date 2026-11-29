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
