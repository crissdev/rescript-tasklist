open Playwright

let seededBoard = async page => {
  await page->Page.goto("/")
  await page->Page.evaluateUnit(`
    (() => {
      const tasks = [
        ["alpha", "Alpha", "todo"],
        ["delta", "Delta", "done"],
        ["bravo", "Bravo", "todo"],
        ["echo", "Echo", "done"],
        ["charlie", "Charlie", "todo"],
      ].map(([id, title, status]) => ({
        id, title, status, description: "",
        createdDate: "2026-01-02T03:04:05.000Z",
        modifiedDate: "2026-01-02T03:04:05.000Z",
      }));
      localStorage.setItem("task-list.tasks.v1", JSON.stringify(tasks));
    })()
  `)
  await page->Page.reload
}

let card = (column, title) =>
  column->Locator.getByRole(#button, ~options={name: title, exact: true})

let expectOrder = (column, titles) =>
  column
  ->Locator.getByTestId("task-card")
  ->Expect.Locator.expect
  ->Expect.Locator.toHaveTexts(titles)

let bounds = async locator =>
  (await locator->Locator.boundingBox)
  ->Nullable.toOption
  ->Option.getOrThrow(~message="Expected a visible element")

let startDrag = async (mouse, source) => {
  await source->Locator.hover
  await mouse->Mouse.down
}

let hoverOnCard = async (target, side) => {
  let {height} = await bounds(target)
  let y = switch side {
  | #upper => 5.
  | #lower => height -. 5.
  }
  let options: Locator.hoverOptions = {position: {x: 20., y}}
  await target->Locator.hoverAt(options)
  await target->Locator.hoverAt(options)
}

test(
  "reorders within a column, clears canceled and unchanged drops, and appends from a card gap",
  withFixtures(async ({page}) => {
    await seededBoard(page)
    let todo = page->Page.getByTestId("column-todo")
    let marker = page->Page.getByTestId("task-insertion-marker")
    let mouse = page->Page.mouse
    let alpha = todo->card("Alpha")
    let bravo = todo->card("Bravo")
    let charlie = todo->card("Charlie")
    await todo->expectOrder(["Alpha", "Bravo", "Charlie"])
    await page->Page.clock->Clock.setFixedTime("2026-01-03T04:05:06.000Z")

    await startDrag(mouse, charlie)
    await hoverOnCard(alpha, #upper)
    await marker->Expect.Locator.expect->Expect.Locator.toBeVisible
    let insertion = await bounds(marker)
    let target = await bounds(alpha)
    (insertion.y +. insertion.height <= target.y)->Expect.bool->Expect.toBe(true)
    await mouse->Mouse.up
    await todo->expectOrder(["Charlie", "Alpha", "Bravo"])
    await marker->Expect.Locator.expect->Expect.Locator.toHaveCount(0)

    await startDrag(mouse, charlie)
    await hoverOnCard(alpha, #lower)
    await marker->Expect.Locator.expect->Expect.Locator.toBeVisible
    await page->Page.keyboard->Keyboard.press("Escape")
    await mouse->Mouse.up
    await marker->Expect.Locator.expect->Expect.Locator.toHaveCount(0)
    await todo->expectOrder(["Charlie", "Alpha", "Bravo"])

    await startDrag(mouse, alpha)
    await hoverOnCard(bravo, #upper)
    await marker->Expect.Locator.expect->Expect.Locator.toBeVisible
    await mouse->Mouse.up
    await marker->Expect.Locator.expect->Expect.Locator.toHaveCount(0)
    await todo->expectOrder(["Charlie", "Alpha", "Bravo"])

    let upper = await bounds(alpha)
    let lower = await bounds(bravo)
    let gapY = (upper.y +. upper.height +. lower.y) /. 2.
    await startDrag(mouse, alpha)
    await hoverOnCard(bravo, #upper)
    await marker->Expect.Locator.expect->Expect.Locator.toBeVisible
    await mouse->Mouse.move(upper.x +. 20., gapY)
    await mouse->Mouse.move(upper.x +. 21., gapY)
    await marker->Expect.Locator.expect->Expect.Locator.toHaveCount(0)
    await mouse->Mouse.up
    await todo->expectOrder(["Charlie", "Bravo", "Alpha"])

    let datePreserved = await page->Page.evaluateBool(`
      JSON.parse(localStorage.getItem("task-list.tasks.v1"))
        .find(task => task.id === "charlie").modifiedDate === "2026-01-02T03:04:05.000Z"
    `)
    datePreserved->Expect.bool->Expect.toBe(true)
    await page->Page.reload
    await todo->expectOrder(["Charlie", "Bravo", "Alpha"])
  }),
)

test(
  "drops below a card in another column and restores the position and status after reload",
  withFixtures(async ({page}) => {
    await seededBoard(page)
    let todo = page->Page.getByTestId("column-todo")
    let done = page->Page.getByTestId("column-done")
    let marker = page->Page.getByTestId("task-insertion-marker")
    let mouse = page->Page.mouse
    let delta = done->card("Delta")
    await done->expectOrder(["Delta", "Echo"])
    await page->Page.clock->Clock.setFixedTime("2026-01-03T04:05:06.000Z")

    await startDrag(mouse, todo->card("Charlie"))
    await hoverOnCard(delta, #lower)
    await marker->Expect.Locator.expect->Expect.Locator.toBeVisible
    let insertion = await bounds(marker)
    let target = await bounds(delta)
    (insertion.y >= target.y +. target.height)->Expect.bool->Expect.toBe(true)
    await mouse->Mouse.up
    await marker->Expect.Locator.expect->Expect.Locator.toHaveCount(0)
    await todo->expectOrder(["Alpha", "Bravo"])
    await done->expectOrder(["Delta", "Charlie", "Echo"])

    let moveSaved = await page->Page.evaluateBool(`
      (() => {
        const task = JSON.parse(localStorage.getItem("task-list.tasks.v1"))
          .find(task => task.id === "charlie");
        return task.status === "done" &&
          task.createdDate === "2026-01-02T03:04:05.000Z" &&
          task.modifiedDate === "2026-01-03T04:05:06.000Z";
      })()
    `)
    moveSaved->Expect.bool->Expect.toBe(true)
    await page->Page.reload
    await todo->expectOrder(["Alpha", "Bravo"])
    await done->expectOrder(["Delta", "Charlie", "Echo"])
  }),
)
