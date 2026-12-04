# CS 174 Assignment 6: Team Web Application

Copied from the instructor's assignment PDF ("Team-Assignment.pdf") so the team can refer to it from any computer. If anything here differs from the PDF or Canvas, the PDF and Canvas are correct.

San José State University, Department of Computer Science. CS 174 Server-Side Web Programming.
**Due Tuesday, December 1. Team assignment.**

## Assignment overview

Your team will design, build, document, and submit a significant server-side web application. The project should address a real or plausible need and demonstrate the server-side programming concepts covered in CS 174. The application may use raw PHP and JavaScript, WordPress, Laravel, or another approved development path.

**Think big.** A strong student project can become the foundation for a larger application. Google and Facebook both began as student projects, but the goal here is a well-designed and working application that your team can complete.

## Learning objectives

- Translate a problem or opportunity into a focused web-application design.
- Implement server-side request handling, application logic, and responses.
- Use forms, validation, persistent data, and appropriate error handling.
- Apply sound practices for security, organization, testing, and deployment.
- Work as a team and explain the design decisions behind the application.

## Project requirements

Regardless of the development path, the finished project should include:

- A clearly defined audience and purpose. The application should do more than display a few static pages.
- At least three meaningful user-facing functions or views, such as creating, searching, editing, filtering, scheduling, commenting, or managing records.
- Server-side processing of requests. Do not implement the project as static HTML with all logic in the browser.
- At least one form or other mechanism for submitting data, with server-side validation and understandable error messages.
- Persistent data when the application needs it, using a database, WordPress data structures, or another approved storage mechanism.
- Reasonable security practices, including protected credentials, input validation, authorization where appropriate, and safe database operations.
- A usable interface and clear navigation, including useful success and failure messages.
- A README or setup document explaining how to install, configure, run, and test the application.

## Development options

| Option | Description and expectations |
| --- | --- |
| 1 Standalone PHP and JavaScript | Build a server-side application using PHP, HTML, CSS, JavaScript, and an appropriate database. You may develop and submit on the instructor's server. A MySQL database instance can be created if needed. **(CoBuild uses this option.)** |
| 2 WordPress plugin | Build a useful plugin that integrates with WordPress rather than merely changing a theme. You may develop and submit on the instructor's server. WordPress and MySQL will be provided. |
| 3 Laravel | Build a Laravel application using routes, controllers, Blade views, validation, migrations, Eloquent, and authentication when appropriate. Your team must arrange its own server environment. |
| 4 Other development path | Propose another server-side framework, language, or platform. Explain why it is appropriate, how it satisfies the requirements, and what environment you will use. Approval is required before development begins. |

## Team proposal (due Tuesday, November 3)

Submit one PDF document for the team. The proposal should be concise but specific enough to show that the project is feasible. Include:

- Team name and the names of all team members.
- Project title and a paragraph describing the problem or opportunity.
- Intended users and the main tasks the application will support.
- Development option and proposed technology stack.
- Major pages, features, or workflows you plan to implement.
- Whether you need a team account on the instructor's server.
- Whether you need a MySQL database on the instructor's server.
- If you selected Option 4, the proposed development environment and reason for using it.
- A preliminary division of responsibilities among team members.

**Approval.** The instructor may ask a team to narrow, expand, or revise its proposal before implementation begins. Proposal approval does not guarantee full credit; the final application is evaluated against the rubric below.

## Recommended milestones

| Date | Milestone | Evidence of progress |
| --- | --- | --- |
| Tuesday, Nov. 3 | Proposal | PDF proposal with project scope, technology choice, users, features, and responsibilities. |
| Tuesday, Nov. 10 | Design checkpoint | Initial data model, route or page map, interface sketches, and a working project skeleton. |
| Tuesday, Nov. 17 | Implementation checkpoint | Core workflow working end to end, with persistent data and server-side validation. |
| Tuesday, Nov. 24 | Final submission | Working application, source code, documentation, and final report. |

## Final submission (due Tuesday, December 1)

Submit one package for the team containing:

- A working application or deployment the instructor can access. Include test credentials if login is required; do not send private personal passwords.
- Complete source code and any database schema, migrations, seed data, plugin files, or configuration instructions needed to run the project.
- A README with installation steps, dependencies, configuration, routes or major workflows, test instructions, and known limitations.
- A final report in PDF format, approximately 3 to 6 pages, describing the intended audience, problem, features, data model, security decisions, testing, and each member's contribution.
- A list of outside libraries, frameworks, code examples, or assets used in the project, with links where appropriate.

## Grading rubric

The project is worth 100 points. The 25-point project scope and difficulty category preserves the original requirement that degree of difficulty account for 25% of the grade. A technically complex project is not rewarded for complexity alone; the application must also be functional and well executed.

| Category | Full-credit standard | Common reasons for lost points | Points |
| --- | --- | --- | --- |
| Project scope and difficulty | Meaningful problem, appropriate challenge, and enough functionality to qualify as a significant application. | Too small, mostly static, copied from a tutorial, or substantially incomplete. | 25 |
| Functionality and completeness | Main workflows work reliably end to end. Proposed features are implemented or their status is documented. | Broken routes, missing core features, dead links, or incomplete workflows. | 25 |
| Server-side implementation | Sound request handling, application structure, forms, validation, responses, and appropriate separation of concerns. | Important logic exists only in client-side JavaScript, or the framework is used superficially. | 15 |
| Data and persistence | Appropriate data model; records are stored and retrieved correctly; operations preserve consistency. | Data is lost, schema design is weak, queries are unsafe, or invalid records are mishandled. | 10 |
| Usability and error handling | Users can navigate, understand actions, recover from input errors, and see useful status messages. | Confusing navigation, unclear forms, missing feedback, unhandled errors, or poor readability. | 10 |
| Security and reliability | Credentials are protected, untrusted input is validated, and relevant authorization and platform threats are addressed. | Hard-coded secrets, unsafe queries, missing authorization, unsafe files, or debug features in deployment. | 5 |
| Code quality and documentation | Readable source; README and report accurately explain setup, design, testing, limitations, and resources. | Missing setup information, undocumented dependencies, misleading claims, or code others cannot run. | 5 |
| Team process and contribution | Team divides work responsibly, integrates its work, meets milestones, and documents contributions fairly. | One person does most of the work, responsibilities are unclear, or contribution statements conflict with the work. | 5 |

## Submission checklist

- Our application can be accessed or run using our instructions.
- Our core workflows work with valid and invalid input.
- Our source code, database files or migrations, and dependencies are included.
- Our README explains installation, configuration, testing, and known limitations.
- Our final report identifies the audience, problem, design, security decisions, and team contributions.
- Our submission identifies external code, libraries, and assets.

## Evaluation notes

- The rubric evaluates the project as a working web application, not only as source files.
- A smaller project that is complete, secure, and well documented may earn more points than a larger project with unfinished core features.
- If a feature is intentionally omitted, explain the decision and its effect in the final report.
- Identify borrowed code, libraries, generated assets, and other external resources. Failure to acknowledge substantial outside work may affect the grade and may raise academic-integrity concerns.
