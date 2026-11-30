// Minimal bindings for the Playwright Test APIs used by the E2E suite.
// Extend them as specs need more of the API.
// - Test API: https://playwright.dev/docs/api/class-test
// - Page: https://playwright.dev/docs/api/class-page
// - Locators: https://playwright.dev/docs/api/class-locator
// - Assertions: https://playwright.dev/docs/test-assertions

module Locator = {
  type t

  // ARIA roles accepted by both Page.getByRole and Locator.getByRole.
  type role = [#button | #combobox | #dialog | #heading | #listitem | #region | #textbox]

  type byRoleOptions = {
    name?: string,
    exact?: bool,
    level?: int,
  }

  @send
  external getByRole: (t, role, ~options: byRoleOptions=?) => t = "getByRole"

  @send
  external getByTestId: (t, string) => t = "getByTestId"

  @send
  external click: t => promise<unit> = "click"

  @send
  external dragTo: (t, t) => promise<unit> = "dragTo"

  @send
  external hover: t => promise<unit> = "hover"

  type position = {x: float, y: float}
  type hoverOptions = {position: position}

  @send
  external hoverAt: (t, hoverOptions) => promise<unit> = "hover"

  type bounds = {x: float, y: float, width: float, height: float}

  @send
  external boundingBox: t => promise<Nullable.t<bounds>> = "boundingBox"

  @send
  external fill: (t, string) => promise<unit> = "fill"

  @send
  external focus: t => promise<unit> = "focus"

  @send
  external press: (t, string) => promise<unit> = "press"

  @send
  external selectOption: (t, string) => promise<array<string>> = "selectOption"
}

module Clock = {
  type t

  @send
  external setFixedTime: (t, string) => promise<unit> = "setFixedTime"
}

module Mouse = {
  type t

  @send
  external down: t => promise<unit> = "down"

  @send
  external up: t => promise<unit> = "up"

  @send
  external move: (t, float, float) => promise<unit> = "move"
}

module Keyboard = {
  type t

  @send
  external press: (t, string) => promise<unit> = "press"
}

module Page = {
  type t

  @get external clock: t => Clock.t = "clock"
  @get external mouse: t => Mouse.t = "mouse"
  @get external keyboard: t => Keyboard.t = "keyboard"

  type viewport = {width: int, height: int}

  @send
  external setViewportSize: (t, viewport) => promise<unit> = "setViewportSize"

  type mediaOptions = {colorScheme: [#light | #dark]}

  @send
  external emulateMedia: (t, mediaOptions) => promise<unit> = "emulateMedia"

  // Playwright accepts a JavaScript expression string for evaluation in the page.
  @send
  external evaluateBool: (t, string) => promise<bool> = "evaluate"

  @send
  external evaluateUnit: (t, string) => promise<unit> = "evaluate"

  type role = Locator.role
  type byRoleOptions = Locator.byRoleOptions

  type byLabelOptions = {exact?: bool}

  // Resolves with the main resource response, which the specs do not use.
  @send
  external goto: (t, string) => promise<unit> = "goto"

  @send
  external reload: t => promise<unit> = "reload"

  @send
  external getByRole: (t, role, ~options: byRoleOptions=?) => Locator.t = "getByRole"

  @send
  external getByLabel: (t, string, ~options: byLabelOptions=?) => Locator.t = "getByLabel"

  @send
  external getByTestId: (t, string) => Locator.t = "getByTestId"
}

// Playwright gives each test a new page in a browser context with isolated storage.
type fixtures = {page: Page.t}

@module("@playwright/test") @scope("test")
external describe: (string, unit => unit) => unit = "describe"

// A test callback that Playwright can read its fixtures from. Create one with `withFixtures`.
type body

// Playwright reads the fixtures a test needs from the source of its callback, whose first parameter
// must be a destructuring pattern. ReScript compiles record patterns to property access instead, so the
// callback is wrapped in a function that destructures every field of `fixtures`.
let withFixtures: (fixtures => promise<unit>) => body = %raw(`
  fn => ({ page }) => fn({ page })
`)

// Playwright records the immediate caller as the test location, so specs must call this external
// directly rather than through a ReScript wrapper.
@module("@playwright/test")
external test: (string, body) => unit = "test"

// `expect` assertions retry until they pass or time out.
module Expect = {
  type value
  @module("@playwright/test")
  external bool: bool => value = "expect"
  @send
  external toBe: (value, bool) => unit = "toBe"

  module Locator = {
    type t

    @module("@playwright/test")
    external expect: Locator.t => t = "expect"

    @get
    external not: t => t = "not"

    @send
    external toBeChecked: t => promise<unit> = "toBeChecked"

    @send
    external toBeFocused: t => promise<unit> = "toBeFocused"

    @send
    external toBeHidden: t => promise<unit> = "toBeHidden"

    @send
    external toBeInViewport: t => promise<unit> = "toBeInViewport"

    @send
    external toBeVisible: t => promise<unit> = "toBeVisible"

    @send
    external toHaveCSS: (t, string, string) => promise<unit> = "toHaveCSS"

    @send
    external toHaveAttribute: (t, string, string) => promise<unit> = "toHaveAttribute"

    @send
    external toHaveCount: (t, int) => promise<unit> = "toHaveCount"

    @send
    external toHaveText: (t, string) => promise<unit> = "toHaveText"

    @send
    external toHaveTexts: (t, array<string>) => promise<unit> = "toHaveText"

    @send
    external toHaveValue: (t, string) => promise<unit> = "toHaveValue"
  }

  module Page = {
    type t

    @module("@playwright/test")
    external expect: Page.t => t = "expect"

    @send
    external toHaveTitle: (t, string) => promise<unit> = "toHaveTitle"
  }
}
