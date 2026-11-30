type writeError = WriteFailed

// Returns None for a missing key or when storage cannot be read.
let read: string => option<string>

// Returns an error when the browser cannot access storage or rejects the write.
let write: (string, string) => result<unit, writeError>

// Returns an error when the browser cannot access storage or rejects the removal.
let remove: string => result<unit, writeError>
