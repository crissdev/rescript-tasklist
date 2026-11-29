open Vitest

module Stacked = {
  @react.component
  let make = (~onErrorClose) => {
    let (isErrorOpen, setErrorOpen) = React.useState(() => false)
    <>
      <Dialog isOpen=true title="Edit task" onClose={_ => ()}>
        <Button onClick={_ => setErrorOpen(_ => true)}> {React.string("Show error")} </Button>
      </Dialog>
      <ErrorDialog
        isOpen=isErrorOpen
        message="Could not save"
        onClose={_ => {
          onErrorClose()
          setErrorOpen(_ => false)
        }}
      />
    </>
  }
}

describe("ErrorDialog", () => {
  test("is hidden when closed", async () => {
    let {locator} = await VitestBrowserReact.render(
      <ErrorDialog isOpen=false message="Could not save" onClose={_ => ()} />,
    )
    await locator
    ->Locator.getByRole(
      #dialog,
      ~options={name: "Could not save", exact: true, includeHidden: true},
    )
    ->Expect.element
    ->Expect.not
    ->Expect.toBeVisible
  })

  test("shows its message and focuses OK", async () => {
    let {locator} = await VitestBrowserReact.render(
      <ErrorDialog isOpen=true message="Could not save" onClose={_ => ()} />,
    )
    let dialog = locator->Locator.getByRole(#dialog, ~options={name: "Could not save", exact: true})
    await dialog->Expect.element->Expect.toBeVisible
    await dialog->Expect.element->Expect.toHaveTextContent("Could not saveOK")
    await dialog
    ->Locator.getByRole(#button, ~options={name: "OK", exact: true})
    ->Expect.element
    ->Expect.toHaveFocus
  })

  test("OK calls onClose", async () => {
    let onClose = Mock.fn()
    let {locator} = await VitestBrowserReact.render(
      <ErrorDialog isOpen=true message="Could not save" onClose={onClose->Mock.toFunction} />,
    )
    await locator->Locator.getByRole(#button, ~options={name: "OK", exact: true})->Locator.click
    await Mock.waitFor(() => onClose->Expect.mock->Expect.toHaveBeenCalledTimes(1))
  })

  test("Escape calls onClose", async () => {
    let onClose = Mock.fn()
    let {locator} = await VitestBrowserReact.render(
      <ErrorDialog isOpen=true message="Could not save" onClose={onClose->Mock.toFunction} />,
    )
    await locator
    ->Locator.getByRole(#dialog, ~options={name: "Could not save", exact: true})
    ->Expect.element
    ->Expect.toBeVisible
    await UserEvent.keyboard("{Escape}")
    await Mock.waitFor(() => onClose->Expect.mock->Expect.toHaveBeenCalledTimes(1))
  })

  test("closing the error leaves the underlying dialog open", async () => {
    let onErrorClose = Mock.fn()
    let {locator} = await VitestBrowserReact.render(
      <Stacked onErrorClose={onErrorClose->Mock.toFunction} />,
    )
    await locator
    ->Locator.getByRole(#button, ~options={name: "Show error", exact: true})
    ->Locator.click
    await locator
    ->Locator.getByRole(#dialog, ~options={name: "Could not save", exact: true})
    ->Expect.element
    ->Expect.toBeVisible
    await locator->Locator.getByRole(#button, ~options={name: "OK", exact: true})->Locator.click
    await locator
    ->Locator.getByRole(#dialog, ~options={name: "Edit task", exact: true})
    ->Expect.element
    ->Expect.toBeVisible
    await locator
    ->Locator.getByRole(
      #dialog,
      ~options={name: "Could not save", exact: true, includeHidden: true},
    )
    ->Expect.element
    ->Expect.not
    ->Expect.toBeVisible
    onErrorClose->Expect.mock->Expect.toHaveBeenCalledTimes(1)
  })
})
