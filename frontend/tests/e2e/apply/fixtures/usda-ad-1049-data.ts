import type { fieldDefinitionsUSDAAD1049 } from "tests/e2e/apply/fixtures/usda-ad-1049-field-definitions";
import type { PrintViewFormData } from "tests/e2e/utils/submission/opportunity-print-view.types";
import { toHappyPathSuffix } from "tests/e2e/utils/submission/print-view-utils";

/**
 * Happy-path test data builder for the USDA AD-1049. Generates unique values using a
 * numeric suffix to prevent collisions across runs. The specs add one place of
 * performance before filling the form.
 */
export const buildUSDAAD1049HappyPathTestData = (
  suffix: number,
): Record<string, string> => {
  const shortSuffix = toHappyPathSuffix(suffix);

  return {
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
  } satisfies Partial<Record<keyof typeof fieldDefinitionsUSDAAD1049, string>>;
};

/**
 * Opportunity data for the USDA AD-1049, generated from forms/specs. Seeded as
 * E2E-AD1049G by build_automatic_opportunities.py and seed_local_db.py. Imported by
 * load-opportunity-config.ts to build the opportunity registry.
 */
export const USDA_AD_1049_GENERATED_OPPORTUNITY_DATA: PrintViewFormData = {
  opportunityId: "1c89b7bf-d9a0-4708-b54e-b080675b9e72",
  opportunityNumber: "E2E-AD1049G-ORG-IND-01",
  formKey: "usdaAd1049Generated",
  expectedPrepopulatedFields: {},
  buildTestData: buildUSDAAD1049HappyPathTestData,
};
