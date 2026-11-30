open Vitest

module ControlledDialog = {
  @react.component
  let make = (~onClose) => {
    let (isOpen, setIsOpen) = React.useState(() => false)

    <>
      <Button onClick={_ => setIsOpen(_ => true)}> {React.string("New task")} </Button>
      <CreateTaskDialog
        isOpen
        onClose={() => {
          onClose()
          setIsOpen(_ => false)
        }}
        onCreate={(~title as _, ~description as _) => ()}
      />
    </>
  }
}

let button = (locator, name) => locator->Locator.getByRole(#button, ~options={name, exact: true})

let nextNativeClose = dialog =>
  Promise.make((resolve, _) => {
    let rec handleClose = () => {
      dialog->HtmlDialog.removeCloseListener(handleClose)
      resolve()
    }
    dialog->HtmlDialog.addCloseListener(handleClose)
  })

describe("CreateTaskDialog", () => {
  [
    ("Cancel", dialog => dialog->button("Cancel")->Locator.click),
    ("Escape", _ => UserEvent.keyboard("{Escape}")),
  ]->Array.forEach(((method, dismiss)) => {
    test(
      method ++ " notifies the parent once and discards the draft",
      async () => {
        let onClose = Mock.fn()
        let {locator} = await VitestBrowserReact.render(
          <ControlledDialog onClose={onClose->Mock.toFunction} />,
        )
        let trigger = locator->button("New task")
        let dialog =
          locator->Locator.getByRole(
            #dialog,
            ~options={name: "New task", exact: true, includeHidden: true},
          )
        let title = dialog->Locator.getByLabelText("Title", ~options={exact: true})
        let description = dialog->Locator.getByLabelText("Description", ~options={exact: true})

        await trigger->Locator.click
        await title->Locator.fill("Draft title")
        await description->Locator.fill("Draft description")

        // The close event is queued after the native dialog closes.
        let nativeClose = dialog->Locator.element->nextNativeClose
        await dismiss(dialog)
        await nativeClose

        onClose->Expect.mock->Expect.toHaveBeenCalledTimes(1)
        await dialog->Expect.element->Expect.not->Expect.toBeVisible
        await trigger->Expect.element->Expect.toHaveFocus

        await trigger->Locator.click
        await title->Expect.element->Expect.toHaveValue("")
        await description->Expect.element->Expect.toHaveValue("")
      },
    )
  })
})
