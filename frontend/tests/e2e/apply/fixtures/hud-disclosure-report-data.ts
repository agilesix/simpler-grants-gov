import type { fieldDefinitionsHUDDisclosureReport } from "tests/e2e/apply/fixtures/hud-disclosure-report-field-definitions";
import type { PrintViewFormData } from "tests/e2e/utils/submission/opportunity-print-view.types";
import { toHappyPathSuffix } from "tests/e2e/utils/submission/print-view-utils";

/** A U.S. address's answers, keyed like the field definitions' `address` helper. */
const usAddress = (prefix: string, street: string) => ({
  [`${prefix}Street1`]: street,
  [`${prefix}City`]: "Dayton",
  [`${prefix}Country`]: "USA: UNITED STATES",
  [`${prefix}State`]: "OH: Ohio",
  [`${prefix}ZipCode`]: "45402",
});

/**
 * Happy-path test data builder for the HUD Applicant/Recipient Disclosure/Update Report.
 * Generates unique values using a numeric suffix to prevent collisions across runs. The
 * specs add one fund source, organization, and person before filling the form. The
 * applicant's UEI is pre-populated and differs by environment, so it isn't checked.
 */
export const buildHUDDisclosureReportHappyPathTestData = (
  suffix: number,
): Record<string, string> => {
  const shortSuffix = toHappyPathSuffix(suffix);

  return {
    reportType: "INITIAL",
    applicantName: `Applicant ${shortSuffix}`,
    ...usAddress("applicant", `${shortSuffix} Main Street`),
    applicantPhone: "9375550100",
    applicantEin: "311234567",
    programName: `HUD Program ${shortSuffix}`,
    requestedAmount: "1250000.00",
    projectName: `Project ${shortSuffix}`,
    ...usAddress("project", `${shortSuffix} River Road`),
    specificProject: "Yes",
    exceeds200000: "Yes",
    sourceAgencyName: `Agency ${shortSuffix}`,
    ...usAddress("sourceAgency", `${shortSuffix} Broad Street`),
    sourceType: "Tax credit",
    sourceAmount: "800000.00",
    sourceExpectedUse: `Use ${shortSuffix}`,
    organizationName: `Builder ${shortSuffix}`,
    organizationParticipation: "Contractor",
    organizationAmount: "900000.00",
    organizationPercent: "72",
    personName: `Person ${shortSuffix}`,
    personCity: "Dayton",
    personParticipation: "Investor",
    personAmount: "60000.00",
    personPercent: "4.8",
  } satisfies Partial<
    Record<keyof typeof fieldDefinitionsHUDDisclosureReport, string>
  >;
};

/**
 * Opportunity data for the HUD Applicant/Recipient Disclosure/Update Report, generated
 * from forms/specs. Seeded as E2E-HUDDRG by build_automatic_opportunities.py and
 * seed_local_db.py. Imported by load-opportunity-config.ts to build the opportunity
 * registry.
 */
export const HUD_DISCLOSURE_REPORT_GENERATED_OPPORTUNITY_DATA: PrintViewFormData =
  {
    opportunityId: "e8e88c5e-ba77-461d-be8e-58f42cf4593a",
    opportunityNumber: "E2E-HUDDRG-ORG-IND-01",
    formKey: "hudDisclosureReportGenerated",
    expectedPrepopulatedFields: {},
    buildTestData: buildHUDDisclosureReportHappyPathTestData,
  };
