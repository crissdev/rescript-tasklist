open Vitest

let task = (id, title): Task.t => {
  let date = Date.fromString("2026-01-02T03:04:05.000Z")
  {id, title, description: "", createdDate: date, status: Todo, modifiedDate: date}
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
