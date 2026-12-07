# The JSON input of `tools/build-cv.mjs`

A plain description of a CV that the generator turns into a valid Candidate
document, applying the import rules (section order, one `Others` per entry,
telephone with dialing code, escaped HTML, date checks). All fields are
optional except `person.givenName` and `person.familyName`. See
[examples/cv.json](../examples/cv.json).

```jsonc
{
  "language": "en",                    // CandidateProfile/@languageCode: two letters
  "id": "my-cv-001",                    // hr:ID value (optional)
  "person": {
    "givenName": "Anna",
    "familyName": "Esempio",
    "email": "anna@example.com",      // or "emails": [...]
    "phones": ["+39 333 0000000"],      // E.164 string, or {"dialing":"39","number":"3330000000","country":"it","type":"mobile"}
                                        // add "label":"Office extension" for your own name: the type becomes "other"
    "address": { "line": "Via di Prova 1", "city": "Cittaprova", "postalCode": "00000", "country": "it" },
    "nationality": "it",                // ISO 3166-1 alpha-2, lower case
    "birthDate": "1990-05-12",          // YYYY, YYYY-MM or YYYY-MM-DD; may be empty or omitted
    "gender": "female",                 // male | female | other | do_not_indicate
    "socialMedia": [{ "type": "linkedin", "url": "https://www.linkedin.com/in/anna-esempio-test" }],
    "websites": ["https://example.org/anna-test"],
    "motherTongues": ["ita"]            // ISO 639-2 codes, or a label for FREE_TEXT
  },
  "summary": "About me. Plain text (paragraphs become <p>) or HTML.",
  "workExperience": [
    {
      "title": "Accounting clerk",
      "employer": "Meccanica Fittizia Srl",
      "city": "Cittaprova", "country": "it",
      "sector": "C",                    // NACE section letter, optional
      "department": "Administration",   // department within the employer, optional
      "start": "2019-09", "end": null, "current": true,
      "activities": ["Bookkeeping.", "Bank reconciliations."],   // or "description": "<ul><li>...</li></ul>"
      "website": "https://example.org"  // organisation website, optional
    }
  ],
  "education": [
    {
      "qualification": "Bachelor in Business Administration",
      "institution": "Università di Cittaprova",
      "city": "Cittaprova", "country": "it",
      "start": "2010", "end": "2014", "ongoing": false,
      "eqf": 6,                         // 1..8
      "grade": "105/110", "thesis": "Management control in SMEs",
      "description": "Main subjects...",
      "fieldOfStudy": "0411",           // ISCED-F code, optional
      "credits": 180, "creditType": "ECTS",
      "link": "https://example.org/university"
    }
  ],
  "languages": [
    { "code": "eng", "listening": "B2", "reading": "B2", "spokenInteraction": "B1", "spokenProduction": "B1", "writing": "B2" },
    { "label": "Swahili", "listening": "A1" }   // label -> FREE_TEXT
  ],
  "digitalSkills": ["Excel", "SAP FI", { "title": "Tools", "skills": ["Git", "Docker"] }],
  "drivingLicences": ["B"],
  "publications": [{ "title": "...", "year": 2025, "authors": "...", "journal": "...", "doi": "https://doi.org/..." }],
  "customSections": [
    { "title": "Personal skills",
      "entries": [{ "title": "Communication", "description": "...", "start": "2020", "end": "2021", "links": [] }] }
  ],
  "sectionsOrder": ["work-experience", "education-training"],   // optional; derived from content when omitted
  "template": { "name": "Template1", "color": "Default", "fontSize": "Medium", "logo": "FirstPage", "pageNumbers": true },
  "closingStatement": {                 // optional, each field optional; the editor does not load it on import
    "statement": "I authorise the processing of my personal data.",   // plain text
    "place": "Comune",
    "date": "2026-09-15"                // YYYY, YYYY-MM or YYYY-MM-DD
  }
}
```

Values outside the codified lists (social media types, telephone types,
driving licence categories, NACE letters, CEFR levels, EQF levels) produce a
warning on stderr: the file still imports, but the editor flags the field.
Impossible dates and blank custom entry titles are errors, because the
importer rejects or flags them.
