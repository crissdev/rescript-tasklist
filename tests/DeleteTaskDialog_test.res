open Vitest

let confirmation = locator =>
  locator->Locator.getByRole(
    #dialog,
    ~options={name: "Delete task?", exact: true, includeHidden: true},
  )

let button = (locator, name) => locator->Locator.getByRole(#button, ~options={name, exact: true})

module Stacked = {
  @react.component
  let make = (~onClose, ~onConfirm, ~onEditClose) => {
    let (isOpen, setIsOpen) = React.useState(() => false)

    <>
      <Dialog isOpen=true title="Edit task" onClose=onEditClose>
        <Button onClick={_ => setIsOpen(_ => true)}> {React.string("Delete")} </Button>
      </Dialog>
      <DeleteTaskDialog
        isOpen
        taskTitle="Write the spec"
        onConfirm
        onClose={() => {
          setIsOpen(_ => false)
          onClose()
        }}
      />
    </>
  }
}

describe("DeleteTaskDialog", () => {
  test("is hidden while closed", async () => {
    let {locator} = await VitestBrowserReact.render(
      <DeleteTaskDialog
        isOpen=false taskTitle="Write the spec" onConfirm={() => ()} onClose={() => ()}
      />,
    )

    await locator->confirmation->Expect.element->Expect.not->Expect.toBeVisible
  })

  test("shows the full confirmation message and focuses Cancel", async () => {
    let {locator} = await VitestBrowserReact.render(
      <DeleteTaskDialog
        isOpen=true
        taskTitle="Review https://example.com/projects/board/delete-confirmation"
        onConfirm={() => ()}
        onClose={() => ()}
      />,
    )
    let dialog = locator->Locator.getByRole(#dialog, ~options={name: "Delete task?", exact: true})

    await dialog->Expect.element->Expect.toBeVisible
    await dialog
    ->Locator.getByRole(#paragraph)
    ->Expect.element
    ->Expect.toHaveTextContent(
      "“Review https://example.com/projects/board/delete-confirmation” will be removed from the board. This can't be undone.",
    )
    await dialog->button("Cancel")->Expect.element->Expect.toHaveFocus
  })

  [
    ("Cancel", dialog => dialog->button("Cancel")->Locator.click),
    ("Escape", _ => UserEvent.keyboard("{Escape}")),
  ]->Array.forEach(((method, dismiss)) => {
    test(
      method ++ " dismisses only the confirmation",
      async () => {
        let onClose = Mock.fn()
        let onConfirm = Mock.fn()
        let onEditClose = Mock.fn()
        let {locator} = await VitestBrowserReact.render(
          <Stacked
            onClose={onClose->Mock.toFunction}
            onConfirm={onConfirm->Mock.toFunction}
            onEditClose={onEditClose->Mock.toFunction}
          />,
        )
        let editDialog =
          locator->Locator.getByRole(#dialog, ~options={name: "Edit task", exact: true})
        let trigger = editDialog->button("Delete")
        let dialog = locator->confirmation

        await trigger->Locator.click
        await dialog->button("Cancel")->Expect.element->Expect.toHaveFocus
        await dismiss(dialog)

        await dialog->Expect.element->Expect.not->Expect.toBeVisible
        await editDialog->Expect.element->Expect.toBeVisible
        await trigger->Expect.element->Expect.toHaveFocus
        await Mock.waitFor(() => onClose->Expect.mock->Expect.toHaveBeenCalledTimes(1))
        onConfirm->Expect.mock->Expect.toHaveBeenCalledTimes(0)
        onEditClose->Expect.mock->Expect.toHaveBeenCalledTimes(0)
      },
    )
  })

  test("Delete calls onConfirm", async () => {
    let onConfirm = Mock.fn()
    let onClose = Mock.fn()
    let {locator} = await VitestBrowserReact.render(
      <DeleteTaskDialog
        isOpen=true
        taskTitle="Write the spec"
        onConfirm={onConfirm->Mock.toFunction}
        onClose={onClose->Mock.toFunction}
      />,
    )

    await locator->confirmation->button("Delete")->Locator.click

    onConfirm->Expect.mock->Expect.toHaveBeenCalledTimes(1)
    onClose->Expect.mock->Expect.toHaveBeenCalledTimes(0)
  })
})
