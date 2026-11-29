open Vitest

describe("StatusSelect", () => {
  test("is found by its label and follows the controlled value", async () => {
    let {locator, rerender} = await VitestBrowserReact.render(
      <StatusSelect value=Task.InProgress onChange={_ => ()} dataTestId="task-status" />,
    )
    let select = locator->Locator.getByLabelText("Status", ~options={exact: true})

    await select->Expect.element->Expect.toHaveDisplayValue("In Progress")
    await select->Expect.element->Expect.toHaveAttribute("data-testid", "task-status")

    await rerender(<StatusSelect value=Task.Done onChange={_ => ()} />)

    await select->Expect.element->Expect.toHaveDisplayValue("Done")
  })

  test("lists the statuses in board order", async () => {
    let {locator} = await VitestBrowserReact.render(
      <StatusSelect value=Task.Todo onChange={_ => ()} />,
    )
    let options =
      locator
      ->Locator.getByRole(#combobox, ~options={name: "Status", exact: true})
      ->Locator.getByRole(#option)

    await options->Locator.nth(0)->Expect.element->Expect.toHaveAccessibleName("To Do")
    await options->Locator.nth(1)->Expect.element->Expect.toHaveAccessibleName("In Progress")
    await options->Locator.nth(2)->Expect.element->Expect.toHaveAccessibleName("Done")
    await options->Locator.nth(3)->Expect.element->Expect.not->Expect.toBeInTheDocument
  })

  test("reports the chosen task status", async () => {
    let onChange = Mock.fn()
    let {locator} = await VitestBrowserReact.render(
      <StatusSelect value=Task.InProgress onChange={onChange->Mock.toFunction} />,
    )
    let select = locator->Locator.getByRole(#combobox, ~options={name: "Status", exact: true})

    await UserEvent.selectOptions(select, "Done")
    onChange->Expect.mock->Expect.toHaveBeenLastCalledWith(Task.Done)

    await UserEvent.selectOptions(select, "To Do")
    onChange->Expect.mock->Expect.toHaveBeenLastCalledWith(Task.Todo)
  })

  test("takes keyboard focus and shows the focus ring", async () => {
    let {locator} = await VitestBrowserReact.render(
      <StatusSelect value=Task.Todo onChange={_ => ()} />,
    )
    let select = locator->Locator.getByRole(#combobox, ~options={name: "Status", exact: true})

    await UserEvent.keyboard("{Tab}")

    await select->Expect.element->Expect.toHaveFocus
    select->FocusRing.expectVisible
  })
})
