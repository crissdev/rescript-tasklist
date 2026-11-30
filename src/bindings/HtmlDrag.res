// React's ReScript bindings type drag handlers as Mouse events and omit DataTransfer.
@get external dataTransfer: ReactEvent.Mouse.t => Dom.dataTransfer = "dataTransfer"
@send external setData: (Dom.dataTransfer, string, string) => unit = "setData"
@set external setEffectAllowed: (Dom.dataTransfer, string) => unit = "effectAllowed"
@set external setDropEffect: (Dom.dataTransfer, string) => unit = "dropEffect"

@get external currentTarget: ReactEvent.Mouse.t => Dom.element = "currentTarget"
@get @return(nullable)
external relatedTarget: ReactEvent.Mouse.t => option<Dom.node> = "relatedTarget"
@send external contains: (Dom.element, Dom.node) => bool = "contains"

let leavesTarget = event =>
  switch event->relatedTarget {
  | Some(node) => !(event->currentTarget->contains(node))
  | None => true
  }

type verticalBounds = {top: float, height: float}
@send external getBoundingClientRect: Dom.element => verticalBounds = "getBoundingClientRect"

let isAboveMidpoint = event => {
  let {top, height} = event->currentTarget->getBoundingClientRect
  event->ReactEvent.Mouse.clientY->Int.toFloat < top +. height /. 2.
}
