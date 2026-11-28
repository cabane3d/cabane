import { expect } from '@playwright/test';
import { Then, When } from '../../support/fixtures';
import { deleteWallButton, planElements, propertiesPanel } from '../../support/locators';
import { isGivenStep } from '../../support/scenario';
import {
  clickPlan,
  expectHandlesAt,
  footprintCenter,
  readWallItem,
  selectedWallItems,
  wallItems,
} from '../../support/walls';

// Steps of specs/walls/select-wall.feature that are not already defined for the Tool bar
// (tool-bar.steps.ts), the Plan view (plan-view.steps.ts) or the draw-wall steps
// (draw-wall.steps.ts): "the project has 1 wall on "Level 0"", "the user chooses the Undo button of
// the Top bar", "the user chooses the Wall tool", "the Select tool is active" are reused as they are.

/** The index in the plan elements list of a wall named by its ordinal; the first one by default. */
const ORDINAL_INDEX: Readonly<Record<string, number>> = { first: 0, second: 1, third: 2 };

function indexOf(ordinal: string | undefined): number {
  return ordinal === undefined ? 0 : (ORDINAL_INDEX[ordinal] ?? 0);
}

// ---- Properties panel (docs/api/walls.md) ----

Then('the Properties panel is displayed', async ({ appPage }) => {
  await expect(propertiesPanel(appPage)).toBeVisible();
});

// "Nothing selected" is text; "Wall" is a heading (docs/api/walls.md).
Then(/^(?:the Properties panel|it) shows "([^"]+)"$/, async ({ appPage }, text: string) => {
  const panel = propertiesPanel(appPage);
  if (text === 'Wall') {
    await expect(panel.getByRole('heading', { name: 'Wall', exact: true })).toBeVisible();
    return;
  }
  await expect(panel).toContainText(text);
});

// ---- Gestures (docs/api/walls.md) ----

When(
  /^the user clicks the plan inside the (?:(first|second|third) )?wall$/,
  async ({ appPage }, ordinal: string | undefined) => {
    const wall = await readWallItem(wallItems(appPage).nth(indexOf(ordinal)));
    await clickPlan(appPage, footprintCenter(wall));
  },
);

// The scenarios draw nothing at (-2000 mm, -2000 mm).
When('the user clicks the plan on an empty part', async ({ appPage }) => {
  await clickPlan(appPage, { x: -2000, y: -2000 });
});

When('the user chooses the Delete wall button of the Properties panel', async ({ appPage }) => {
  await deleteWallButton(appPage).click();
});

// The focus is on the page: the scenarios never put it in a field.
When(/^the user (?:presses|pressed) Delete$/, async ({ appPage }) => {
  await appPage.keyboard.press('Delete');
});

// ---- Selection (docs/api/walls.md) ----

// A Given selects the wall: the Select tool is active (press V), then a click inside the wall.
// A Then only checks it. The same wording serves both.
Then(
  /^the (?:(first|second|third) )?wall is selected$/,
  async ({ appPage, $bddContext }, ordinal: string | undefined) => {
    const index = indexOf(ordinal);
    if (isGivenStep($bddContext)) {
      await appPage.keyboard.press('v');
      const wall = await readWallItem(wallItems(appPage).nth(index));
      await clickPlan(appPage, footprintCenter(wall));
    }
    await expect(wallItems(appPage).nth(index)).toHaveAttribute('data-selected', 'true');
  },
);

Then(/^only the (first|second|third) wall is selected$/, async ({ appPage }, ordinal: string) => {
  await expect(selectedWallItems(appPage)).toHaveCount(1);
  await expect(wallItems(appPage).nth(indexOf(ordinal))).toHaveAttribute('data-selected', 'true');
});

Then('nothing is selected', async ({ appPage }) => {
  // A count of zero means something only when the list describing the plan is shown.
  await expect(planElements(appPage)).toHaveCount(1);
  await expect(selectedWallItems(appPage)).toHaveCount(0);
});

Then('the plan shows a handle at each end of the wall', async ({ appPage }) => {
  const wall = await readWallItem(wallItems(appPage).nth(0));
  await expectHandlesAt(appPage, [wall.start, wall.end]);
});
