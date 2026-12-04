import type { fieldDefinitionsForeignRelationships } from "tests/e2e/apply/fixtures/foreign-relationships-field-definitions";
import type { PrintViewFormData } from "tests/e2e/utils/submission/opportunity-print-view.types";
import { toHappyPathSuffix } from "tests/e2e/utils/submission/print-view-utils";

/**
 * Happy-path test data builder for the Disclosure of Foreign Relationships. Generates
 * unique values using a numeric suffix to prevent collisions across runs. The radio
 * definitions name the answer to click, so their values only record it.
 */
export const buildForeignRelationshipsHappyPathTestData = (
  suffix: number,
): Record<string, string> => {
  const shortSuffix = toHappyPathSuffix(suffix);

  return {
    organizationName: `Organization ${shortSuffix}`,
    ein: "123456789",
    talentRecruitment: "Yes",
    talentRecruitmentDetails: `Talent program details ${shortSuffix}`,
    foreignFunding: "No",
    foreignOwned: "No",
    whollyForeignOwned: "No",
    ventureCapital: "Yes",
    foreignAffiliation: "No",
    salesTransfers: "No",
    relatedForeignBusiness: "No",
    foreignInstitution: "No",
  } satisfies Partial<
    Record<keyof typeof fieldDefinitionsForeignRelationships, string>
  >;
};

/**
 * Opportunity data for the Disclosure of Foreign Relationships, generated from
 * forms/specs. Seeded as E2E-FORRELG by build_automatic_opportunities.py and
 * seed_local_db.py. Imported by load-opportunity-config.ts to build the opportunity
 * registry.
 */
export const FOREIGN_RELATIONSHIPS_GENERATED_OPPORTUNITY_DATA: PrintViewFormData =
  {
    opportunityId: "35c1a802-1eca-4df3-86f8-d192b1428856",
    opportunityNumber: "E2E-FORRELG-ORG-IND-01",
    formKey: "foreignRelationshipsGenerated",
    expectedPrepopulatedFields: {},
    buildTestData: buildForeignRelationshipsHappyPathTestData,
  };
