@react.component
let make = (~title: string) => {
  <li
    dataTestId="task-card"
    className="w-full rounded-card border border-border bg-surface px-card-x py-card-y text-left shadow-card"
  >
    <p className="line-clamp-card-title text-card-title text-ink wrap-anywhere">
      {React.string(title)}
    </p>
  </li>
}
