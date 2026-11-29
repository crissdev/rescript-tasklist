let hasTitle = title => title->String.trim != ""

@react.component
let make = (~initialTitle="", ~initialDescription="", ~onSubmit, ~children=?, ~actions) => {
  let (title, setTitle) = React.useState(() => initialTitle)
  let (description, setDescription) = React.useState(() => initialDescription)
  let (showTitleError, setShowTitleError) = React.useState(() => false)

  let changeTitle = value => {
    setTitle(_ => value)
    if showTitleError && hasTitle(value) {
      setShowTitleError(_ => false)
    }
  }

  let submit = event => {
    ReactEvent.Form.preventDefault(event)
    if hasTitle(title) {
      onSubmit(~title, ~description)
    } else {
      setShowTitleError(_ => true)
    }
  }

  <form className="flex flex-col gap-dialog-stack" onSubmit=submit noValidate=true>
    <div className="flex flex-col gap-fields">
      <TextInput
        label="Title"
        name="title"
        required=true
        value=title
        onChange=changeTitle
        error=?{showTitleError ? Some("Title is required") : None}
      />
      <Textarea
        label="Description"
        name="description"
        value=description
        onChange={value => setDescription(_ => value)}
      />
      {children->Option.getOr(React.null)}
    </div>
    <div className="flex flex-wrap items-center justify-end gap-actions"> actions </div>
  </form>
}
