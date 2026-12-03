import "simpler-forms";
import "./form.tsp";
using SimplerForms;
namespace Forms.FNS906;
@UI.layout(FNS906Questionnaire)
model FNS906QuestionnaireLayout {
  /** Federal grant recipients must maintain accounting systems that meet the standards in 2 CFR § 200.302. FNS uses your answers to evaluate how your organization manages federal funds. Whether your accounting system meets those standards can affect your eligibility for an award. This questionnaire applies to competitive and noncompetitive grant programs. */
  @UI.label("Organization")
  section0: {
    organizationName: FNS906Questionnaire.organizationName;
    organizationUei: FNS906Questionnaire.organizationUei;
  };

  @UI.label("Accounting system and financial controls")
  section1: {
    federalAward: FNS906Questionnaire.federalAward;
    accountingSoftware: FNS906Questionnaire.accountingSoftware;
    programFunds: FNS906Questionnaire.programFunds;
    dedicatedMonitoring: FNS906Questionnaire.dedicatedMonitoring;
    separateDuties: FNS906Questionnaire.separateDuties;
    allocateEffort: FNS906Questionnaire.allocateEffort;
    managementSystem: FNS906Questionnaire.managementSystem;
  };

  @UI.label("Audit history")
  section2: {
    audited: FNS906Questionnaire.audited;
    qualifiedOpinion: FNS906Questionnaire.qualifiedOpinion;
    materialWeakness: FNS906Questionnaire.materialWeakness;
    significantDeficiency: FNS906Questionnaire.significantDeficiency;
  };

  @UI.label("Additional information") section3: {
    hyperlink: FNS906Questionnaire.hyperlink;
    additionalInformation: FNS906Questionnaire.additionalInformation;
  };

  /** I certify that the above information is complete and correct to the best of my knowledge. */
  @UI.label("Authorized representative and submission")
  section4: {
    signature: FNS906Questionnaire.signature;
    signatureDate: FNS906Questionnaire.signatureDate;
    authorizedRepresentative: FNS906Questionnaire.authorizedRepresentative;
    phone: FNS906Questionnaire.phone;
    email: FNS906Questionnaire.email;
  };
}
