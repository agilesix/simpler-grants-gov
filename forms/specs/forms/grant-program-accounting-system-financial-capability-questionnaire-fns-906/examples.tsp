import "./form.tsp";

namespace Forms.FNS906.Examples;

/**
 * Synthetic output for preview. Organization and representative values stand in for a saved
 * SF-424 or SF-424 Mandatory. The signature and date represent values added at submission.
 * The Single Audit Act example records the report in Additional information.
 */
const noAudit: FNS906Questionnaire = #{
  organizationName: "Illustrative Nutrition Services",
  organizationUei: "EXAMPLE12345",
  federalAward: false,
  accountingSoftware: true,
  programFunds: true,
  dedicatedMonitoring: true,
  separateDuties: true,
  allocateEffort: true,
  managementSystem: true,
  audited: false,
  signature: "ILLUSTRATIVE SUBMISSION CONTEXT",
  signatureDate: plainDate.fromISO("2026-10-25"),
  authorizedRepresentative: #{ firstName: "Jordan", lastName: "Lee" },
  phone: "2025550100",
  email: "contact@example.org",
};

const singleAuditAct: FNS906Questionnaire = #{
  organizationName: "Illustrative Nutrition Services",
  organizationUei: "EXAMPLE12345",
  federalAward: false,
  accountingSoftware: true,
  programFunds: true,
  dedicatedMonitoring: true,
  separateDuties: true,
  allocateEffort: true,
  managementSystem: true,
  audited: true,
  signature: "ILLUSTRATIVE SUBMISSION CONTEXT",
  signatureDate: plainDate.fromISO("2026-10-25"),
  authorizedRepresentative: #{ firstName: "Jordan", lastName: "Lee" },
  phone: "2025550100",
  email: "contact@example.org",
  qualifiedOpinion: false,
  materialWeakness: true,
  significantDeficiency: false,
  additionalInformation: "Illustrative audit report issued under the Single Audit Act; no real report is submitted.",
};
