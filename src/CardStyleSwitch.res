let options = [
  (CardStyle.Normal, "Normal", "card-style-normal"),
  (CardStyle.Relaxed, "Relaxed", "card-style-relaxed"),
]

@react.component
let make = (~cardStyle, ~onChange) => {
  let groupId = React.useId()

  <fieldset
    role="radiogroup"
    ariaLabelledby={groupId}
    className="inline-flex rounded-control border border-border bg-surface-muted p-segment-inset"
  >
    <legend id={groupId} className="sr-only"> {React.string("Card style")} </legend>
    {options
    ->Array.map(((style, label, testId)) =>
      <label
        key={testId}
        className="relative cursor-pointer rounded-segment px-segment-x py-segment-y text-label text-ink-muted hover:text-ink has-checked:bg-surface has-checked:text-ink has-checked:shadow-segment has-focus-visible:outline-focus has-focus-visible:outline-offset-focus has-focus-visible:outline-focus-ring"
      >
        <input
          type_="radio"
          name={groupId}
          className="sr-only"
          checked={cardStyle == style}
          onChange={_ => onChange(style)}
          dataTestId={testId}
        />
        {React.string(label)}
      </label>
    )
    ->React.array}
  </fieldset>
}
