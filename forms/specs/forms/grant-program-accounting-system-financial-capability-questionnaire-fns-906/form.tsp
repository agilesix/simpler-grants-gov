import "simpler-forms-sgg";
import "form-library-xml";
import "simpler-forms";
import "#forms/index.tsp";
import "#questions/person/index.tsp";
import "#questions/organization/index.tsp";
import "#questions/certification/index.tsp";
import "#questions/types/yes-no.tsp";
import "./examples.tsp";
using SimplerForms;
namespace Forms.FNS906;

model CoverRepresentative {
  ...Questions.People.PersonName;
}
@@UI.readOnly(CoverRepresentative.prefix);
@@Meta.role(CoverRepresentative.prefix, ResponseRole.systemValue);
@@UI.readOnly(CoverRepresentative.firstName);
@@Meta.role(CoverRepresentative.firstName, ResponseRole.systemValue);
@@UI.readOnly(CoverRepresentative.middleName);
@@Meta.role(CoverRepresentative.middleName, ResponseRole.systemValue);
@@UI.readOnly(CoverRepresentative.lastName);
@@Meta.role(CoverRepresentative.lastName, ResponseRole.systemValue);
@@UI.readOnly(CoverRepresentative.suffix);
@@Meta.role(CoverRepresentative.suffix, ResponseRole.systemValue);
@@doc(CoverRepresentative.prefix, "From the application cover.");
@@doc(CoverRepresentative.firstName, "From the application cover.");
@@doc(CoverRepresentative.middleName, "From the application cover.");
@@doc(CoverRepresentative.lastName, "From the application cover.");
@@doc(CoverRepresentative.suffix, "From the application cover.");

/** FNS reviews the accounting system, internal controls and audit findings for each applicant. */
@Meta.form(#{
  id: "grant-program-accounting-system-financial-capability-questionnaire-fns-906",
  formName: "Grant Program Accounting System & Financial Capability Questionnaire (FNS-906)",
})
@GrantsGov.form(#{
  legacyFormId: 832,
  shortFormName: "FNS_906",
  formVersion: "1.0",
  agencyCode: "SGG",
  ombNumber: "0584-0512",
  expirationDate: "2025-07-31",
})
@example(
  Examples.noAudit,
  #{
    title: "No audit in the last five fiscal years",
    description: "Audit followups are absent and disabled. All context is synthetic.",
  }
)
@example(
  Examples.singleAuditAct,
  #{
    title: "Audited organization with three independent followups",
    description: "All three findings have answers. Additional information records that the synthetic report was issued under the Single Audit Act.",
  }
)
model FNS906Questionnaire {
  /** Pre-populated from the SF-424 or SF-424 Mandatory for this application. */
  @UI.label("Legal Organization Name")
  @UI.widget(Rendering.Widget.Text)
  @UI.readOnly
  @Meta.role(ResponseRole.systemValue)
  organizationName: Questions.Organizations.OrgName;

  /** Pre-populated from the SF-424 or SF-424 Mandatory for this application. */
  @UI.label("UEI Number")
  @UI.widget(Rendering.Widget.Text)
  @UI.readOnly
  @Meta.role(ResponseRole.systemValue)
  organizationUei: Questions.Organizations.OrgUei;

  @UI.label("1.  Has your organization received a Federal award within the past 3 years?")
  @UI.widget(Rendering.Widget.Radio)
  @Meta.role(ResponseRole.applicantInput)
  federalAward: Questions.Types.YesNo;

  @UI.label("2.  Does your organization utilize accounting software to manage your financial records?")
  @UI.widget(Rendering.Widget.Radio)
  @Meta.role(ResponseRole.applicantInput)
  accountingSoftware: Questions.Types.YesNo;

  @UI.label("3.  Does your accounting system identify the receipt and expenditure of program funds separately for each grant?")
  @UI.widget(Rendering.Widget.Radio)
  @Meta.role(ResponseRole.applicantInput)
  programFunds: Questions.Types.YesNo;

  @UI.label("4.  Does your organization have a dedicated individual responsible for monitoring organizational funds, such as an accountant or a finance manager?")
  @UI.widget(Rendering.Widget.Radio)
  @Meta.role(ResponseRole.applicantInput)
  dedicatedMonitoring: Questions.Types.YesNo;

  @UI.label("5.  Does your organization separate the duties for staff handling the approval of transactions and the recording and payment of funds?")
  @UI.widget(Rendering.Widget.Radio)
  @Meta.role(ResponseRole.applicantInput)
  separateDuties: Questions.Types.YesNo;

  @UI.label("6.  Does your organization have the ability to specifically identify and allocate employee effort to an applicable program?")
  @UI.widget(Rendering.Widget.Radio)
  @Meta.role(ResponseRole.applicantInput)
  allocateEffort: Questions.Types.YesNo;

  @UI.label("7.  Does your organization have a property/inventory management system in place to track location and value of equipment purchased under the award?")
  @UI.widget(Rendering.Widget.Radio)
  @Meta.role(ResponseRole.applicantInput)
  managementSystem: Questions.Types.YesNo;

  /** If yes, answer all three audit findings. For a report issued under the Single Audit Act, say so in Additional information. Otherwise, enter a link to the audit report or upload a copy on the separate Attachments form. */
  @UI.label("Has your organization been audited within the last five fiscal years?")
  @UI.widget(Rendering.Widget.Radio)
  @Meta.role(ResponseRole.applicantInput)
  audited: Questions.Types.YesNo;

  /** Required if the applicant reports an audit in the last five fiscal years. */
  @UI.label("2.  If your organization has been audited within the last 5 fiscal years, was there a “Qualified Opinion” or an “Adverse Opinion”?")
  @UI.widget(Rendering.Widget.Radio)
  @UI.enabledWhen(FNS906Questionnaire.audited, true)
  @Validation.requiredWhen(FNS906Questionnaire.audited, true)
  @Meta.role(ResponseRole.applicantInput)
  qualifiedOpinion?: Questions.Types.YesNo;

  /** Required if the applicant reports an audit in the last five fiscal years. */
  @UI.label("3.  If your organization has been audited within the last 5 fiscal years, was there a “Material Weakness” disclosed?")
  @UI.widget(Rendering.Widget.Radio)
  @UI.enabledWhen(FNS906Questionnaire.audited, true)
  @Validation.requiredWhen(FNS906Questionnaire.audited, true)
  @Meta.role(ResponseRole.applicantInput)
  materialWeakness?: Questions.Types.YesNo;

  /** Required if the applicant reports an audit in the last five fiscal years. */
  @UI.label("4.  If your organization has been audited within the last 5 fiscal years, was there a “Significant Deficiency” disclosed?")
  @UI.widget(Rendering.Widget.Radio)
  @UI.enabledWhen(FNS906Questionnaire.audited, true)
  @Validation.requiredWhen(FNS906Questionnaire.audited, true)
  @Meta.role(ResponseRole.applicantInput)
  significantDeficiency?: Questions.Types.YesNo;

  @UI.label("Hyperlink (if available)")
  @UI.widget(Rendering.Widget.Text)
  @minLength(1)
  @maxLength(200)
  @Meta.role(ResponseRole.applicantInput)
  hyperlink?: string;

  @UI.label("Additional information including expanding on responses in previous sections")
  @UI.widget(Rendering.Widget.TextArea)
  @minLength(1)
  @maxLength(3000)
  @Meta.role(ResponseRole.applicantInput)
  additionalInformation?: string;

  /** Completed by Grants.gov upon submission. */
  @UI.label("Authorized Representative's Signature")
  @UI.widget(Rendering.Widget.Text)
  @UI.readOnly
  @Meta.role(ResponseRole.systemValue)
  @Sgg.postPopulate(Sgg.PostPopulationRule.signature)
  signature?: Questions.Certifications.Signature;

  /** Completed by Grants.gov upon submission. */
  @UI.label("Date")
  @UI.widget(Rendering.Widget.Text)
  @UI.readOnly
  @Meta.role(ResponseRole.systemValue)
  @Sgg.postPopulate(Sgg.PostPopulationRule.currentDate)
  signatureDate?: plainDate;

  /** Name from the SF-424 or SF-424 Mandatory for this application. */
  @UI.label("Authorized Representative")
  @UI.readOnly
  @Meta.role(ResponseRole.systemValue)
  authorizedRepresentative: CoverRepresentative;

  /** Pre-populated from the SF-424 or SF-424 Mandatory for this application. */
  @UI.label("Phone")
  @UI.widget(Rendering.Widget.Text)
  @UI.readOnly
  @Meta.role(ResponseRole.systemValue)
  phone: Questions.People.PersonPhoneNumber;

  /** Pre-populated from the SF-424 or SF-424 Mandatory for this application. */
  @UI.label("Email")
  @UI.widget(Rendering.Widget.Text)
  @UI.readOnly
  @Meta.role(ResponseRole.systemValue)
  email: Questions.People.PersonEmail;
}
