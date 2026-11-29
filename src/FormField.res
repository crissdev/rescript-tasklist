// Class names shared by the labelled form controls. See "Form fields" in docs/DESIGN.md.

let fieldClassName = "flex flex-col gap-field"

let labelClassName = "text-label text-ink"

let controlClassName = (~invalid) => {
  let borderColor = invalid ? "border-danger" : "border-border-strong"
  `w-full rounded-control border ${borderColor} bg-surface px-input-x py-input-y text-input text-ink focus-visible:outline-focus focus-visible:outline-offset-focus focus-visible:outline-focus-ring`
}

let eventValue = (event): string => ReactEvent.Form.currentTarget(event)["value"]
