@react.component
let make = (~label, ~value, ~onChange, ~name=?, ~required=?, ~dataTestId=?, ~error=?) => {
  let id = React.useId()
  let errorId = `${id}-error`
  let invalid = error->Option.isSome

  <div className=FormField.fieldClassName>
    <label htmlFor=id className=FormField.labelClassName> {React.string(label)} </label>
    <input
      id
      type_="text"
      className={FormField.controlClassName(~invalid)}
      value
      onChange={event => onChange(FormField.eventValue(event))}
      ariaInvalid=?{invalid ? Some(#"true") : None}
      ariaDescribedby=?{invalid ? Some(errorId) : None}
      ?name
      ?required
      ?dataTestId
    />
    {switch error {
    | Some(message) =>
      <p id=errorId className="text-caption text-danger"> {React.string(message)} </p>
    | None => React.null
    }}
  </div>
}
