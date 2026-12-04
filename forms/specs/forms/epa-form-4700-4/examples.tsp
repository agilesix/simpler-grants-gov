import "#questions/certification/index.tsp";
import "./form.tsp";
import "#questions/types/codes.tsp";

namespace Forms.EPA47004;

@@example(
  EPA47004,
  #{
    applicantName: "Riverbend Environmental Learning Center",
    applicantAddress: #{
      address: "125 Riverbend Avenue\nSuite 200",
      city: "Albany",
      state: Questions.Types.StateCode.NY,
      zipCode: "12207-1234",
    },
    samUei: "EPA123456789",
    pointOfContactName: "Jordan Lee",
    pointOfContactPhoneNumber: "202-555-0142",
    pointOfContactEmail: "jordan.lee@example.org",
    pointOfContactTitle: "Program Director",
    federalFinancialAssistance: false,
    civilRightsLawsuitQuestion1: "No pending civil rights lawsuits or administrative complaints.",
    civilRightsLawsuitQuestion2: "No civil rights lawsuits or administrative complaints were decided against the organization within the past year.",
    civilRightsLawsuitQuestion3: "No federal civil rights compliance reviews were conducted within the past two years.",
    constructionFederalAssistance: true,
    constructionNewFacilities: true,
    notice1: true,
    notice2: true,
    notice3: true,
    notice4: true,
    demographicData: true,
    policy: true,
    policyExplanation: "Avery Morgan, Civil Rights Coordinator, 125 Riverbend Avenue, Suite 200, Albany, NY 12207-1234. Email: avery.morgan@example.org. Telephone: 202-555-0186. Fax: 202-555-0187.",
    programExplanation: "The center has adopted grievance procedures with instructions for submitting a complaint, review timelines and an appeal process. Procedures are available at https://example.org/grievance-procedures.",
    applicantSignature: #{
      aorTitle: "Executive Director",
      aorSignature: "Avery Example",
      submittedDate: Questions.Certifications.DateSigned.fromISO("2026-12-01"),
    },
  },
  #{
    title: "Completed example with synthetic signer",
    description: "Synthetic answers show what completed submission values look like.",
  }
);

@@example(
  EPA47004,
  #{
    applicantName: "Riverbend Environmental Learning Center",
    applicantAddress: #{
      address: "125 Riverbend Avenue\nSuite 200",
      city: "Albany",
      state: Questions.Types.StateCode.NY,
      zipCode: "12207-1234",
    },
    samUei: "EPA123456789",
    pointOfContactName: "Jordan Lee",
    pointOfContactPhoneNumber: "202-555-0142",
    pointOfContactEmail: "jordan.lee@example.org",
    pointOfContactTitle: "Program Director",
    applicantSignature: #{ aorTitle: "Executive Director" },
  },
  #{
    title: "Applicant draft with required answers",
    description: "Fictional organization and contact details with synthetic application-supplied UEI. Optional answers, signature and submission date remain absent.",
  }
);
