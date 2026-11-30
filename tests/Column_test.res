open Vitest

%%raw("import '../src/index.css'")

@get external clientHeight: Dom.element => int = "clientHeight"
@get external scrollHeight: Dom.element => int = "scrollHeight"

let task = (id, title, ~description=""): Task.t => {
  let date = Date.fromString("2026-01-02T03:04:05.000Z")
  {id, title, description, createdDate: date, status: Todo, modifiedDate: date}
}

test("names each column by its status heading", async () => {
  let {locator} = await VitestBrowserReact.render(
    <>
      <Column status=Todo tasks=[] />
      <Column status=InProgress tasks=[] />
      <Column status=Done tasks=[] />
    </>,
  )
  await locator
  ->Locator.getByRole(#region, ~options={name: "To Do", exact: true})
  ->Expect.element
  ->Expect.toBeVisible
  await locator
  ->Locator.getByRole(#region, ~options={name: "In Progress", exact: true})
  ->Expect.element
  ->Expect.toBeVisible
  await locator
  ->Locator.getByRole(#region, ~options={name: "Done", exact: true})
  ->Expect.element
  ->Expect.toBeVisible
})

test("renders task titles in the order provided", async () => {
  let {locator} = await VitestBrowserReact.render(
    <Column status=Todo tasks=[task("1", "Second task"), task("2", "First task")] />,
  )
  let items = locator->Locator.getByRole(#list)->Locator.getByRole(#listitem)
  await items->Locator.nth(0)->Expect.element->Expect.toHaveTextContent("Second task")
  await items->Locator.nth(1)->Expect.element->Expect.toHaveTextContent("First task")
  await items->Locator.nth(2)->Expect.element->Expect.not->Expect.toBeInTheDocument
})

test("shows an empty state without a task list", async () => {
  let {locator} = await VitestBrowserReact.render(<Column status=Done tasks=[] />)
  let region = locator->Locator.getByRole(#region, ~options={name: "Done", exact: true})
  await region->Locator.getByRole(#paragraph)->Expect.element->Expect.toHaveTextContent("No tasks")
  await region->Locator.getByRole(#list)->Expect.element->Expect.not->Expect.toBeInTheDocument
  await region->Locator.getByRole(#listitem)->Expect.element->Expect.not->Expect.toBeInTheDocument
})

test("renders a relaxed task title and a three-line plain-text description", async () => {
  let description = "**Review** <strong>the plan</strong>\nSecond line\nThird line\nFourth line"
  let {locator} = await VitestBrowserReact.render(
    <Column status=Todo cardStyle=Relaxed tasks=[task("1", "Planning", ~description)] />,
  )
  let paragraphs = locator->Locator.getByRole(#listitem)->Locator.getByRole(#paragraph)
  await paragraphs->Locator.nth(0)->Expect.element->Expect.toHaveTextContent("Planning")

  let preview = paragraphs->Locator.nth(1)
  await preview
  ->Expect.element
  ->Expect.toHaveTextContent(
    "**Review** <strong>the plan</strong> Second line Third line Fourth line",
  )
  let element = preview->Locator.element
  let visibleHeight = element->clientHeight
  Expect.value(visibleHeight)->Expect.toEqual(54)
  Expect.value(element->scrollHeight > visibleHeight)->Expect.toEqual(true)
})

test("omits the description and its gap from relaxed cards with blank descriptions", async () => {
  let {locator} = await VitestBrowserReact.render(
    <Column
      status=Todo
      cardStyle=Relaxed
      tasks=[task("1", "No description"), task("2", "Blank description", ~description=" \n ")]
    />,
  )
  let cards = locator->Locator.getByRole(#listitem)
  for index in 0 to 1 {
    let card = cards->Locator.nth(index)
    await card
    ->Locator.getByRole(#paragraph)
    ->Locator.nth(1)
    ->Expect.element
    ->Expect.not
    ->Expect.toBeInTheDocument
    card->Locator.element->clientHeight->Expect.value->Expect.toEqual(44)
  }
})
