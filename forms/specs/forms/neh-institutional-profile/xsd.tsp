import "#mapping/transforms.tsp";
import "@typespec/xml";
import "form-library-xml";
import "simpler-forms";
import "#mapping/targets.tsp";
import "./form.tsp";
using TypeSpec.Xml;
using SimplerForms;
namespace XSD.NehInstitution;
alias grantsGovXml = Mappings.Target.grantsGovXml;
alias Institution = Forms.NehInstitution.NehInstitutionInstitution;
alias PreviousApplications = Forms.NehInstitution.NehInstitutionPreviousApplications;
@nsDeclarations
enum Namespaces {
  form: "http://apply.grants.gov/forms/NEHInstitutionalProfile-V1.0",
  globLib: "http://apply.grants.gov/system/GlobalLibrary-V2.0",
}
@name("NEHInstitutionalProfile")
@GrantsGov.xsd("https://apply07.grants.gov/apply/forms/schemas/NEHInstitutionalProfile-V1.0.xsd")
@Mapping.from(grantsGovXml, Forms.NehInstitution.InstitutionalProfile)
@ns(Namespaces.form)
model WireRoot {
  @attribute
  @ns(Namespaces.form)
  @name("FormVersion")
  formVersion: "1.0";

  @Mapping.from(grantsGovXml, Institution.operating_budget_band)
  @ns(Namespaces.form)
  @name("OperatingBudget")
  operatingBudget: string;

  @Mapping.from(grantsGovXml, Institution.full_time_staff_band)
  @ns(Namespaces.form)
  @name("FullTimeStaff")
  fullTimeStaff: string;

  @Mapping.from(grantsGovXml, Institution.part_time_staff_band)
  @ns(Namespaces.form)
  @name("PartTimeStaff")
  partTimeStaff: string;

  @Mapping.from(grantsGovXml, Institution.volunteer_band)
  @ns(Namespaces.form)
  @name("Volunteers")
  volunteers: string;

  @Mapping.from(grantsGovXml, Institution.days_open_band)
  @ns(Namespaces.form)
  @name("DaysOpen")
  daysOpen: string;

  @Mapping.from(grantsGovXml, PreviousApplications.first_neh_application)
  @Mapping.transform(Mappings.Transforms.Transformation.booleanToYesNo)
  @ns(Namespaces.form)
  @name("NewToAgency")
  newToAgency?: string;

  @Mapping.from(grantsGovXml, PreviousApplications.first_program_application)
  @Mapping.transform(Mappings.Transforms.Transformation.booleanToYesNo)
  @ns(Namespaces.form)
  @name("NewToProgram")
  newToProgram?: string;
}
