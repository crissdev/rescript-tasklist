open Vitest

let date = Date.fromTime(0.)
let task: Task.t = {
  id: "task-1",
  title: "Write the spec",
  description: "Describe the dialog",
  status: InProgress,
  createdDate: date,
  modifiedDate: date,
}

let dialog = locator =>
  locator->Locator.getByRole(
    #dialog,
    ~options={name: "Edit task", exact: true, includeHidden: true},
  )
let title = locator => locator->Locator.getByLabelText("Title", ~options={exact: true})
let description = locator => locator->Locator.getByLabelText("Description", ~options={exact: true})
let status = locator =>
  locator->Locator.getByRole(#combobox, ~options={name: "Status", exact: true})
let button = (locator, name) => locator->Locator.getByRole(#button, ~options={name, exact: true})

let recordSave = mock => {
  let record = mock->Mock.toFunction
  (~title, ~description, ~status) => record((title, description, status))
}

module ControlledDialog = {
  @react.component
  let make = (~onSave, ~onClose, ~onDelete=() => ()) => {
    let (selectedTask, setSelectedTask) = React.useState(() => None)

    <>
      <Button onClick={_ => setSelectedTask(_ => Some(task))}> {React.string("Edit")} </Button>
      <EditTaskDialog
        task=selectedTask
        onSave
        onDelete
        onClose={() => {
          onClose()
          setSelectedTask(_ => None)
        }}
      />
    </>
  }
}

describe("EditTaskDialog", () => {
  test("opens with the task's saved values and focuses Title", async () => {
    let {locator} = await VitestBrowserReact.render(
      <ControlledDialog
        onSave={(~title as _, ~description as _, ~status as _) => ()} onClose={() => ()}
      />,
    )
    let form = locator->dialog

    await form->Expect.element->Expect.not->Expect.toBeVisible
    await locator->button("Edit")->Locator.click
    await form->Expect.element->Expect.toBeVisible
    await form->title->Expect.element->Expect.toHaveValue("Write the spec")
    await form->title->Expect.element->Expect.toHaveFocus
    await form->description->Expect.element->Expect.toHaveValue("Describe the dialog")
    await form->status->Expect.element->Expect.toHaveDisplayValue("In Progress")
  })

  test("Save reports the edited title, description and status", async () => {
    let onSave = Mock.fn()
    let onClose = Mock.fn()
    let {locator} = await VitestBrowserReact.render(
      <EditTaskDialog
        task={Some(task)}
        onSave={recordSave(onSave)}
        onClose={onClose->Mock.toFunction}
        onDelete={() => ()}
      />,
    )
    let form = locator->dialog

    await form->title->Locator.fill("Review the spec")
    await form->description->Locator.fill("Check the examples")
    await UserEvent.selectOptions(form->status, "Done")
    await form->button("Save")->Locator.click

    onSave->Expect.mock->Expect.toHaveBeenCalledTimes(1)
    onSave
    ->Expect.mock
    ->Expect.toHaveBeenLastCalledWith(("Review the spec", "Check the examples", Task.Done))
    onClose->Expect.mock->Expect.toHaveBeenCalledTimes(0)
  })

  test("Delete reports one request and keeps the edit dialog open", async () => {
    let onSave = Mock.fn()
    let onClose = Mock.fn()
    let onDelete = Mock.fn()
    let {locator} = await VitestBrowserReact.render(
      <ControlledDialog
        onSave={recordSave(onSave)}
        onClose={onClose->Mock.toFunction}
        onDelete={onDelete->Mock.toFunction}
      />,
    )
    await locator->button("Edit")->Locator.click
    let form = locator->dialog
    let delete = form->button("Delete")

    await delete->Expect.element->Expect.toBeVisible
    await delete->Expect.element->Expect.toHaveAttribute("type", "button")
    await delete->Locator.click

    onDelete->Expect.mock->Expect.toHaveBeenCalledTimes(1)
    onSave->Expect.mock->Expect.toHaveBeenCalledTimes(0)
    onClose->Expect.mock->Expect.toHaveBeenCalledTimes(0)
    await form->Expect.element->Expect.toBeVisible
  })

  test("an empty title shows the shared form error without saving", async () => {
    let onSave = Mock.fn()
    let {locator} = await VitestBrowserReact.render(
      <EditTaskDialog
        task={Some(task)} onSave={recordSave(onSave)} onClose={() => ()} onDelete={() => ()}
      />,
    )
    let form = locator->dialog

    await form->title->Locator.fill("")
    await form->button("Save")->Locator.click

    await form->title->Expect.element->Expect.toHaveAccessibleDescription("Title is required")
    await form->Expect.element->Expect.toBeVisible
    onSave->Expect.mock->Expect.toHaveBeenCalledTimes(0)
  })

  [
    ("Cancel", form => form->button("Cancel")->Locator.click),
    ("Escape", _ => UserEvent.keyboard("{Escape}")),
  ]->Array.forEach(((method, dismiss)) => {
    test(
      method ++ " closes the dialog and discards edits",
      async () => {
        let onSave = Mock.fn()
        let onClose = Mock.fn()
        let {locator} = await VitestBrowserReact.render(
          <ControlledDialog onSave={recordSave(onSave)} onClose={onClose->Mock.toFunction} />,
        )
        let trigger = locator->button("Edit")
        let form = locator->dialog

        await trigger->Locator.click
        await form->title->Locator.fill("Draft title")
        await form->description->Locator.fill("Draft description")
        await UserEvent.selectOptions(form->status, "Done")
        await dismiss(form)

        await form->Expect.element->Expect.not->Expect.toBeVisible
        await trigger->Locator.click
        await form->title->Expect.element->Expect.toHaveValue("Write the spec")
        await form->description->Expect.element->Expect.toHaveValue("Describe the dialog")
        await form->status->Expect.element->Expect.toHaveDisplayValue("In Progress")
        onClose->Expect.mock->Expect.toHaveBeenCalledTimes(1)
        onSave->Expect.mock->Expect.toHaveBeenCalledTimes(0)
      },
    )
  })
})
