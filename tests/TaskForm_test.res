open Vitest

let submitButton = <button type_="submit"> {React.string("Save")} </button>
let save = locator => locator->Locator.getByRole(#button, ~options={name: "Save", exact: true})
let titleInput = locator => locator->Locator.getByLabelText("Title", ~options={exact: true})

let recordSubmission = mock => {
  let record = mock->Mock.toFunction
  (~title, ~description) => record((title, description))
}

describe("TaskForm", () => {
  test(
    "shows both labelled fields with their initial values and renders the caller's extra field",
    async () => {
      let {locator} = await VitestBrowserReact.render(
        <TaskForm
          initialTitle="Buy groceries"
          initialDescription="Milk and eggs"
          onSubmit={(~title as _, ~description as _) => ()}
          actions=submitButton
        >
          <TextInput label="Status" value="To Do" onChange={_ => ()} />
        </TaskForm>,
      )

      await locator->titleInput->Expect.element->Expect.toHaveValue("Buy groceries")
      await locator
      ->Locator.getByLabelText("Description", ~options={exact: true})
      ->Expect.element
      ->Expect.toHaveValue("Milk and eggs")
      await locator
      ->Locator.getByLabelText("Status", ~options={exact: true})
      ->Expect.element
      ->Expect.toHaveValue("To Do")
    },
  )

  test("submits the entered title and plain-text description", async () => {
    let onSubmit = Mock.fn()
    let {locator} = await VitestBrowserReact.render(
      <TaskForm onSubmit={recordSubmission(onSubmit)} actions=submitButton />,
    )

    await locator->titleInput->Locator.fill("  Write the spec  ")
    await locator
    ->Locator.getByLabelText("Description", ~options={exact: true})
    ->Locator.fill("First line
<b>Second line</b>")
    await locator->save->Locator.click

    onSubmit->Expect.mock->Expect.toHaveBeenCalledTimes(1)
    onSubmit
    ->Expect.mock
    ->Expect.toHaveBeenLastCalledWith((
      "  Write the spec  ",
      "First line
<b>Second line</b>",
    ))
  })

  ["", "   "]->Array.forEach(title => {
    let testName = title == "" ? "rejects an empty title" : "rejects a whitespace-only title"
    test(
      testName,
      async () => {
        let onSubmit = Mock.fn()
        let {locator} = await VitestBrowserReact.render(
          <TaskForm
            initialTitle=title onSubmit={recordSubmission(onSubmit)} actions=submitButton
          />,
        )
        let input = locator->titleInput
        let message = locator->Locator.getByRole(#paragraph)

        await input->Expect.element->Expect.toBeRequired
        await message->Expect.element->Expect.not->Expect.toBeInTheDocument
        await locator->save->Locator.click

        onSubmit->Expect.mock->Expect.toHaveBeenCalledTimes(0)
        await input->Expect.element->Expect.toHaveAttribute("aria-invalid", "true")
        await input->Expect.element->Expect.toHaveClass("border-danger")
        await input->Expect.element->Expect.toHaveAccessibleDescription("Title is required")
        await message->Expect.element->Expect.toBeVisible
        await message->Expect.element->Expect.toHaveTextContent("Title is required")
        await message->Expect.element->Expect.toHaveClass("text-caption")
        await message->Expect.element->Expect.toHaveClass("text-danger")
      },
    )
  })

  test("clears the error when a title is entered and allows submission", async () => {
    let onSubmit = Mock.fn()
    let {locator} = await VitestBrowserReact.render(
      <TaskForm onSubmit={recordSubmission(onSubmit)} actions=submitButton />,
    )
    let input = locator->titleInput
    let message = locator->Locator.getByRole(#paragraph)

    await locator->save->Locator.click
    await message->Expect.element->Expect.toBeVisible
    await input->Locator.fill(" ")
    await message->Expect.element->Expect.toBeVisible
    await input->Locator.fill("Write the spec")

    await message->Expect.element->Expect.not->Expect.toBeInTheDocument
    await input->Expect.element->Expect.not->Expect.toHaveAttribute("aria-invalid", "true")
    await input->Expect.element->Expect.not->Expect.toHaveClass("border-danger")
    await locator->save->Locator.click
    onSubmit->Expect.mock->Expect.toHaveBeenCalledTimes(1)
    onSubmit->Expect.mock->Expect.toHaveBeenLastCalledWith(("Write the spec", ""))
  })
})
