import type { fieldDefinitionsSFLLLGenerated } from "tests/e2e/apply/fixtures/sflll-generated-field-definitions";
import type { PrintViewFormData } from "tests/e2e/utils/submission/opportunity-print-view.types";
import { toHappyPathSuffix } from "tests/e2e/utils/submission/print-view-utils";

/** A U.S. address's answers, keyed like the field definitions' `address` helper. */
const usAddress = (prefix: string, street: string) => ({
  [`${prefix}Street1`]: street,
  [`${prefix}City`]: "Milwaukee",
  [`${prefix}State`]: "WI: Wisconsin",
  [`${prefix}ZipCode`]: "53202",
});

/**
 * Happy-path test data builder for the Disclosure of Lobbying Activities (SF-LLL), as a
 * prime's initial filing. Generates unique values using a numeric suffix to prevent
 * collisions across runs. The specs fill one individual performing services.
 */
export const buildSFLLLGeneratedHappyPathTestData = (
  suffix: number,
): Record<string, string> => {
  const shortSuffix = toHappyPathSuffix(suffix);

  return {
    federalActionType: "Grant",
    federalActionStatus: "Initial Award",
    reportType: "Initial Filing",
    entityType: "Prime",
    awardeeName: `Awardee ${shortSuffix}`,
    ...usAddress("awardee", `${shortSuffix} Lakeshore Drive`),
    awardeeDistrict: "WI-004",
    federalAgency: "Environmental Protection Agency",
    federalActionNumber: `EPA-${shortSuffix}`,
    awardAmount: "500000.00",
    registrantFirstName: "Dana",
    registrantLastName: `Whitfield${shortSuffix}`,
    ...usAddress("registrant", `${shortSuffix} K Street`),
    individualFirstName: "Priya",
    individualLastName: `Natarajan${shortSuffix}`,
    ...usAddress("individual", `${shortSuffix} Market Street`),
    signerFirstName: "Marcus",
    signerLastName: `Lee${shortSuffix}`,
    signerTitle: "Executive Director",
    signerTelephone: "4145550142",
  } satisfies Partial<
    Record<keyof typeof fieldDefinitionsSFLLLGenerated, string>
  >;
};

/**
 * Opportunity data for the Disclosure of Lobbying Activities (SF-LLL), generated from
 * forms/specs. Seeded as E2E-SFLLLG by build_automatic_opportunities.py and
 * seed_local_db.py. Imported by load-opportunity-config.ts to build the opportunity
 * registry.
 */
export const SFLLL_GENERATED_OPPORTUNITY_DATA: PrintViewFormData = {
  opportunityId: "3ef32621-a66c-444e-9335-de0c6ac93792",
  opportunityNumber: "E2E-SFLLLG-ORG-IND-01",
  formKey: "sflllGenerated",
  // Item 7 is read-only and pre-populated from the opportunity's assistance listing.
  expectedPrepopulatedFields: {
    federal_program_name: "Technical Agricultural Assistance",
    assistance_listing_number: "10.960",
  },
  buildTestData: buildSFLLLGeneratedHappyPathTestData,
};
