let statusValue = (status: Task.status) =>
  switch status {
  | Todo => "todo"
  | InProgress => "in-progress"
  | Done => "done"
  }

let statuses = Board.columns(Board.default)

@react.component
let make = (~value, ~onChange, ~dataTestId=?) => {
  let id = React.useId()

  <div className=FormField.fieldClassName>
    <label htmlFor=id className=FormField.labelClassName> {React.string("Status")} </label>
    <select
      id
      className={FormField.controlClassName(~invalid=false)}
      value={statusValue(value)}
      onChange={event => {
        let selectedValue = FormField.eventValue(event)
        switch statuses->Array.find(status => statusValue(status) == selectedValue) {
        | Some(status) => onChange(status)
        | None => ()
        }
      }}
      ?dataTestId
    >
      {statuses
      ->Array.map(status => {
        let value = statusValue(status)
        <option key=value value> {React.string(Task.statusLabel(status))} </option>
      })
      ->React.array}
    </select>
  </div>
}
