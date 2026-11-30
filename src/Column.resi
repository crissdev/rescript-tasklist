@react.component
let make: (~status: Task.status, ~tasks: array<Task.t>, ~cardStyle: CardStyle.t=?) => Jsx.element
