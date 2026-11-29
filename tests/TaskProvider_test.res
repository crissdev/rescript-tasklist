open Vitest

module Consumer = {
  @react.component
  let make = () => {
    switch TaskContext.use() {
    | None => React.string("Missing provider")
    | Some({state, dispatch}) =>
      <button
        ariaLabel="Create task"
        onClick={_ =>
          dispatch(
            Create({
              id: "one",
              title: "First task",
              description: "Details",
              date: Date.fromString("2026-01-02T03:04:05.000Z"),
            }),
          )}
      >
        {React.string(state.tasks->Array.map(task => task.title)->Array.join(", "))}
      </button>
    }
  }
}

module Nested = {
  @react.component
  let make = () =>
    <div>
      <Consumer />
    </div>
}

test("nested components can read and update shared task state", async () => {
  let {locator} = await VitestBrowserReact.render(
    <TaskProvider>
      <Nested />
    </TaskProvider>,
  )
  let button = locator->Locator.getByRole(#button, ~options={name: "Create task", exact: true})
  await button->Locator.click
  await button->Expect.element->Expect.toHaveTextContent("First task")
})
