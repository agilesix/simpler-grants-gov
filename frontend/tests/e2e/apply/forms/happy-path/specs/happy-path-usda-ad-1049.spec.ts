/**
 * @feature Apply - Application Form Happy Path
 * @featureFile e2e/apply/forms/happy-path/features/happy-path-forms.feature
 * @scenario Application form completion happy path - USDA AD-1049 (Generated)
 */

import {
  test,
  type BrowserContext,
  type Page,
  type TestInfo,
} from "@playwright/test";
import { USDA_AD_1049_GENERATED_OPPORTUNITY_DATA } from "tests/e2e/apply/fixtures/usda-ad-1049-data";
import {
  USDA_AD_1049_FORM_CONFIG,
  USDA_AD_1049_FORM_MATCHER,
  USDA_AD_1049_PLACES,
} from "tests/e2e/apply/fixtures/usda-ad-1049-field-definitions";
import { VALID_TAGS } from "tests/e2e/tags";
import { createApplication } from "tests/e2e/utils/application/create-application-utils";
import { authenticateE2eUser } from "tests/e2e/utils/auth/authenticate-e2e-user-utils";
import { skipNonChromeOnStaging } from "tests/e2e/utils/auth/skip-non-chrome-staging-utils";
import { addFieldListEntries } from "tests/e2e/utils/forms/field-list-utils";
import { openForm } from "tests/e2e/utils/forms/form-navigation-utils";
import { fillFormPartial } from "tests/e2e/utils/forms/general-forms-filling";
import { clickSaveButton } from "tests/e2e/utils/forms/save-form-utils";
import { verifyFormStatusAfterSave } from "tests/e2e/utils/forms/verify-form-status-utils";

const { APPLY_FORMS, FULL_REGRESSION } = VALID_TAGS;

const OPPORTUNITY_URL = `/opportunity/${USDA_AD_1049_GENERATED_OPPORTUNITY_DATA.opportunityId}`;

// Skip non-Chrome browsers in staging
test.beforeEach(({ page: _ }, testInfo) => {
  skipNonChromeOnStaging(testInfo);
});

test(
  "Application form completion happy path - USDA AD-1049 (Generated)",
  { tag: [APPLY_FORMS, FULL_REGRESSION] },
  async (
    { page, context }: { page: Page; context: BrowserContext },
    testInfo: TestInfo,
  ) => {
    test.setTimeout(300_000); // 5 min timeout

    const isMobile = testInfo.project.name.match(/[Mm]obile/);

    // Given the user is logged in
    await authenticateE2eUser(page, context, !!isMobile);

    // And the user has started an application
    await createApplication(page, OPPORTUNITY_URL);

    // When the user opens the form
    const opened = await openForm(page, USDA_AD_1049_FORM_MATCHER);
    if (!opened) {
      throw new Error("Could not open USDA AD-1049 (Generated)");
    }

    // And adds a place of performance, which fillForm can't do
    await addFieldListEntries(page, USDA_AD_1049_PLACES, 1);

    // And fills out the form with valid test data
    await fillFormPartial(
      testInfo,
      page,
      USDA_AD_1049_FORM_CONFIG.fields,
      USDA_AD_1049_GENERATED_OPPORTUNITY_DATA.buildTestData(Date.now()),
    );

    // And clicks Save
    await clickSaveButton(page, USDA_AD_1049_FORM_CONFIG.saveButtonTestId);

    // Then the form saves with no errors
    await verifyFormStatusAfterSave(page, "complete");
  },
);
