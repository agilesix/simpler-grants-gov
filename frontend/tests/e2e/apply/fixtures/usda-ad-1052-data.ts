import type { fieldDefinitionsUSDAAD1052 } from "tests/e2e/apply/fixtures/usda-ad-1052-field-definitions";
import type { PrintViewFormData } from "tests/e2e/utils/submission/opportunity-print-view.types";
import { toHappyPathSuffix } from "tests/e2e/utils/submission/print-view-utils";

/**
 * Happy-path test data builder for the USDA AD-1052. Generates unique values using a
 * numeric suffix to prevent collisions across runs. The specs add one place of
 * performance before filling the form.
 */
export const buildUSDAAD1052HappyPathTestData = (
  suffix: number,
): Record<string, string> => {
  const shortSuffix = toHappyPathSuffix(suffix);

  return {
    fiscalYear: "2030",
    certificationType: "Single State Agency",
    street1: `${shortSuffix} Campus Drive`,
    street2: `Building ${shortSuffix}`,
    city: `City ${shortSuffix}`,
    county: "Story",
    country: "USA: UNITED STATES",
    state: "IA: Iowa",
    zipCode: "50011",
    workplacesNotIdentified: "true",
    organizationName: `Organization ${shortSuffix}`,
    projectName: `Project ${shortSuffix}`,
    prefix: "Dr.",
    firstName: `First${shortSuffix}`,
    middleName: `Mid${shortSuffix}`,
    lastName: `Last${shortSuffix}`,
    suffix: "PhD",
    title: `Director ${shortSuffix}`,
  } satisfies Partial<Record<keyof typeof fieldDefinitionsUSDAAD1052, string>>;
};

/**
 * Opportunity data for the USDA AD-1052, generated from forms/specs. Seeded as
 * E2E-AD1052G by build_automatic_opportunities.py and seed_local_db.py. Imported by
 * load-opportunity-config.ts to build the opportunity registry.
 */
export const USDA_AD_1052_GENERATED_OPPORTUNITY_DATA: PrintViewFormData = {
  opportunityId: "029b9b84-e1ea-41c3-9186-3c25c41cc0a1",
  opportunityNumber: "E2E-AD1052G-ORG-IND-01",
  formKey: "usdaAd1052Generated",
  expectedPrepopulatedFields: {},
  buildTestData: buildUSDAAD1052HappyPathTestData,
};
