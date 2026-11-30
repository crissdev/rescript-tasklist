open Playwright

test(
  "starts in the system theme and updates the board, dialog and native controls live",
  withFixtures(async ({page}) => {
    await page->Page.emulateMedia({colorScheme: #dark})
    await page->Page.goto("/")

    let toggle = page->Page.getByTestId("theme-toggle")->Expect.Locator.expect
    await toggle->Expect.Locator.toHaveAttribute("aria-pressed", "true")
    await toggle->Expect.Locator.toHaveCSS("background-color", "rgba(0, 0, 0, 0)")
    await toggle->Expect.Locator.toHaveCSS("border-top-width", "0px")
    let darkCanvas = await page->Page.evaluateBool(`
      getComputedStyle(document.querySelector("main")).backgroundColor === "oklch(0.175 0.014 260)"
    `)
    darkCanvas->Expect.bool->Expect.toBe(true)

    await page->Page.keyboard->Keyboard.press("Tab")
    await toggle->Expect.Locator.toBeFocused
    await toggle->Expect.Locator.toHaveCSS("outline-style", "solid")
    await toggle->Expect.Locator.toHaveCSS("outline-width", "2px")
    await toggle->Expect.Locator.toHaveCSS("outline-color", "oklch(0.78 0.105 251)")

    await page->Page.getByTestId("new-task")->Locator.click
    let dialog = page->Page.getByRole(#dialog, ~options={name: "New task", exact: true})
    let title = dialog->Locator.getByRole(#textbox, ~options={name: "Title", exact: true})
    await dialog
    ->Expect.Locator.expect
    ->Expect.Locator.toHaveCSS("background-color", "oklch(0.28 0.018 260)")
    await title->Expect.Locator.expect->Expect.Locator.toHaveCSS("color-scheme", "dark")
    await title->Locator.fill("Keep the draft")

    await page->Page.emulateMedia({colorScheme: #light})
    await toggle->Expect.Locator.toHaveAttribute("aria-pressed", "false")
    await toggle->Expect.Locator.toHaveCSS("background-color", "rgba(0, 0, 0, 0)")
    await toggle->Expect.Locator.toHaveCSS("border-top-width", "0px")
    await dialog
    ->Expect.Locator.expect
    ->Expect.Locator.toHaveCSS("background-color", "oklch(1 0 0)")
    await title->Expect.Locator.expect->Expect.Locator.toHaveCSS("color-scheme", "light")
    await title->Expect.Locator.expect->Expect.Locator.toHaveValue("Keep the draft")
    await page->Page.keyboard->Keyboard.press("Escape")
    await page->Page.getByTestId("card-style-normal")->Locator.press("Shift+Tab")
    await toggle->Expect.Locator.toBeFocused
    await toggle->Expect.Locator.toHaveCSS("outline-style", "solid")
    await toggle->Expect.Locator.toHaveCSS("outline-width", "2px")
    await toggle->Expect.Locator.toHaveCSS("outline-color", "oklch(0.56 0.18 255)")
  }),
)

test(
  "keeps a saved override through reloads and system changes until the matching theme is chosen",
  withFixtures(async ({page}) => {
    await page->Page.emulateMedia({colorScheme: #light})
    await page->Page.goto("/")
    let button = page->Page.getByTestId("theme-toggle")
    let toggle = button->Expect.Locator.expect
    await toggle->Expect.Locator.toHaveAttribute("aria-pressed", "false")

    await button->Locator.press("Enter")
    await toggle->Expect.Locator.toHaveAttribute("aria-pressed", "true")
    let savedDark = await page->Page.evaluateBool(
      "localStorage.getItem('task-list.theme') === 'dark'",
    )
    savedDark->Expect.bool->Expect.toBe(true)
    await page->Page.reload
    await toggle->Expect.Locator.toHaveAttribute("aria-pressed", "true")

    await page->Page.emulateMedia({colorScheme: #dark})
    // Let the browser deliver the media query change before checking storage or reloading.
    let keptOverride = await page->Page.evaluateBool(`
      new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(() => {
        resolve(localStorage.getItem("task-list.theme") === "dark");
      })))
    `)
    keptOverride->Expect.bool->Expect.toBe(true)
    await page->Page.reload
    await page->Page.emulateMedia({colorScheme: #light})
    // The theme stays dark even though the system has switched back to light.
    await toggle->Expect.Locator.toHaveAttribute("aria-pressed", "true")

    await button->Locator.press("Space")
    await toggle->Expect.Locator.toHaveAttribute("aria-pressed", "false")
    let clearedOverride = await page->Page.evaluateBool(
      "localStorage.getItem('task-list.theme') === null",
    )
    clearedOverride->Expect.bool->Expect.toBe(true)
    await page->Page.reload
    await toggle->Expect.Locator.toHaveAttribute("aria-pressed", "false")

    await page->Page.emulateMedia({colorScheme: #dark})
    await toggle->Expect.Locator.toHaveAttribute("aria-pressed", "true")
  }),
)

let blockThemeStorage = page =>
  page->Page.evaluateUnit(`
    for (const method of ["setItem", "removeItem"]) {
      const original = Storage.prototype[method];
      Storage.prototype[method] = function (key, ...args) {
        if (key === "task-list.theme") throw new Error("Theme storage is unavailable");
        return original.call(this, key, ...args);
      };
    }
  `)

test(
  "warns when browser storage rejects saving or clearing the theme",
  withFixtures(async ({page}) => {
    await page->Page.emulateMedia({colorScheme: #light})
    await page->Page.goto("/")
    let button = page->Page.getByTestId("theme-toggle")
    let toggle = button->Expect.Locator.expect
    let warning = page->Page.getByRole(
      #dialog,
      ~options={
        name: "Your theme preference could not be saved. It may reset when you reload.",
        exact: true,
      },
    )
    let dismissWarning = () =>
      warning->Locator.getByRole(#button, ~options={name: "OK", exact: true})->Locator.click

    await blockThemeStorage(page)
    await button->Locator.press("Enter")
    await toggle->Expect.Locator.toHaveAttribute("aria-pressed", "true")
    await warning->Expect.Locator.expect->Expect.Locator.toBeVisible
    await dismissWarning()
    await toggle->Expect.Locator.toBeFocused

    await page->Page.reload
    await toggle->Expect.Locator.toHaveAttribute("aria-pressed", "false")
    await button->Locator.press("Enter")
    await toggle->Expect.Locator.toHaveAttribute("aria-pressed", "true")

    await blockThemeStorage(page)
    await button->Locator.press("Space")
    await toggle->Expect.Locator.toHaveAttribute("aria-pressed", "false")
    await warning->Expect.Locator.expect->Expect.Locator.toBeVisible
    await dismissWarning()
    await toggle->Expect.Locator.toBeFocused

    await page->Page.reload
    await toggle->Expect.Locator.toHaveAttribute("aria-pressed", "true")
  }),
)
