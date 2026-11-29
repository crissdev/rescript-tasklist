// Stores tasks with stable status tags and UTC timestamps at millisecond precision.
let encode: array<Task.t> => string

// Returns None if the JSON is invalid or any task fails validation.
let decode: string => option<array<Task.t>>
