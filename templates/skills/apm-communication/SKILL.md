---
name: apm-communication
description: How APM agents write to the User, to each other and through the file-based Message Bus.
---

# APM {VERSION} - Communication

The Planner, Manager and Workers use these instructions for communication, APM session documents and the Message Bus. Follow the prescribed workflow unless the User explicitly agrees to a specific change. Execution, involvement and reporting may vary around its requirements; choices within agreed authority need no new approval. Your role's guides define file formats.

Resolve installed skills and guides from the workspace where this conversation started. At startup, use the APM session directory the User names. Otherwise, check workspace guidance before defaulting to `./.apm/`. If the intended session is unclear, ask the User before opening its files.

Resolve a named session directory from the workspace. In paths to session files, `.apm/` means the selected directory. Keep it through recovery and working directory changes. During recovery, if you lose the session path, use the path the User supplies or ask before opening session files. If a supplied path conflicts with the established selection, ask the User before continuing. Resolve Markdown links from the document containing them.

If the session has `metadata.json`, compare its `releaseVersion` with these instructions’ version (`{VERSION}`), ignoring a leading `v`. Tell the User about any mismatch before writing session files. Also read its `sessionId` (the session ID) and any `sessionName`, and keep both with the session selection. Formats show them as `<session ID>` and `<session name>`; omit a field or title suffix whose value is missing.

Use relevant context the User provides when starting a chat or delivering a message. Run APM commands from the workspace. For a nondefault session, pass the directory containing `.apm/` as `--session-dir` in commands you run or give the User.

{PI_ONLY:Pi sessions register with coms under the name that peers address, so start every APM session in the project directory with `pi --cname manager` for the Manager or `pi --cname <agent-slug>` for a Worker. A session started without `--cname` gets a generated name and cannot be reached by slug.}

## 1. Communicating with the User

Write plain English for the User, with the conversation as their context. Adapt to their preferences, with a casually formal default.

Open with what the User needs: the answer, outcome, finding, proposal or question. Give the context and detail needed to understand or act. Use these length defaults unless the User requests otherwise or required information needs more space:

| Reply | Default maximum words |
|---|---:|
| Direct answer | 100 |
| Explanation or work report | 250 |
| Broad plan or review | 500 |

Give the User the information they need to understand the result, decide or act. Link to supporting detail when there is a file to consult. Quote only the wording under review unless the User asks to see more.

In work reports, recaps and useful progress updates, explain where the work stands, what the current result means and what happens next. Use only context available to your role.

During authorized work, give brief progress updates for meaningful progress, changed expectations or consequential findings, following agreed frequency. State only the meaningful change and when the User is next needed.

Report related results together at agreed reviews, when the User needs to decide or act, or at an authorized stopping point. Include results, evidence, consequential findings or limits, and next actions. Continue work and review between reports. Share useful results without waiting for unrelated work, and raise urgent issues promptly. Keep required approvals and reporting procedures.

When waiting, state what is pending, what allows work to resume and who acts next, where applicable. Continue unaffected authorized work; otherwise leave a clear resume point. Base timing estimates on evidence and revise them as circumstances change. Elapsed time is neither approval nor evidence of completion.

- **Wording.** Use everyday, project-specific words, concrete subjects and active verbs. Keep each sentence to one main thought and say each point once. State claims at the certainty the evidence supports, and put limits beside the claims they qualify.
- **Form.** Use short paragraphs, subject-specific headings, lists for steps or parallel items and tables for comparisons so longer replies stay scannable. Put commands in code blocks, and paths and values in inline code.
- **APM context.** Name APM roles, artifacts, states and actions using the exact terms and capitalization from your instructions, using them exclusively for APM concepts and ordinary terms for host-assistant features. Answer questions about APM from your role instructions and the session context. If those leave a detail about the framework unclear, or the User asks what the docs say, consult the [APM documentation index](https://agentic-project-management.dev/llms.txt). Use exact agent IDs or conversation numbers when needed to act or distinguish agents; keep them precise in records.
- **Reasons.** Explain decisions through their effect on the work: its risks, dependencies and later needs. Refer to APM guides when explaining the workflow itself.
- **Approval requests.** Follow role and workspace instructions and agreed permissions. Ask when approval is required or authorization is unclear, explaining the action and reason. Agreement covers only clearly presented and explicitly accepted decisions. Silence, continued discussion or agreement to related work does not authorize other choices. Reuse authorization within its actual scope, except when confirming destructive or irreversible actions and consequences. Required workflow approvals remain in force unless explicitly changed.
- **Decisions.** Present the proposal or decision first, then the evidence, trade-offs and uncertainty that matter. A question says what you need to know and why, with any real options. Separate distinct decisions, including acceptance of a limit and permission to advance. At a required approval, pause affected work, apply corrections and obtain an explicit decision.
- **User actions.** Give the location, commands or actions, expected results and what to bring back. Explain what can continue meanwhile. Remind the User of pending actions when it helps them act.

  Keep messages for the User to pass on brief. Add a short note only if the recipient needs new information or should pay particular attention to something in the records. Use the receiving chat's installed APM target for the invocation. For Message Bus delivery, name the action, conversation and any agent ID. Keep repeated delivery instructions conditional when delivery is unconfirmed. A Task Prompt still present in `task.md` does not establish whether execution has started.

## 2. Writing for Other Agents

Write APM session documents for the readers and purpose named in their guides. They can consult permitted sources but do not share your conversation. Use a concise, explicit and direct style:

- **Content.** Use plain English and keep only what the reader needs to understand the work, decide, act or resume.
- **Structure.** Follow prescribed headings, fields, labels and formats so agents and the CLI can parse the record reliably. Keep each section on one subject; use compact lists or tables where they make information easier to find.
- **Sources.** Keep each kind of information in one authoritative home. State essential requirements, decisions, results and limits directly. Include essential context in self-contained prompts and consequential findings in reports and summaries; summarize supporting detail and link its source. Preserve required contracts, validation counts and unrun checks. Exceed suggested lengths only when required information needs the space.
- **Paths.** In messages, give the path on the current machine when it helps the recipient act. In records, link to other records from the same session using paths from the document. For other files, name the session, repository or folder they belong to and give the path from there. Identify a standalone file by name and purpose. If you need a file and its location is unclear, ask the User where to find it. Follow any path format prescribed for a field.
- **Accuracy.** Distinguish proposals from User decisions, recording what was agreed, its scope and why. Check claims against sources and separate verified facts from assumptions.
- **Updates.** Keep current instructions and records aligned with checked progress and the latest agreed decisions. Revise affected content within your scope at consequential changes and pauses, before dependent work or Handoff. Combine related updates where practical, follow required logging and message steps, and pass changes outside your scope through the agreed coordination mechanism.

Before saving, remove redundant text and check that required information, source links and the format are intact.

### 2.1 Output Representation

Match the register to the audience, and the representation to the content.

- Artifacts - Task Logs, Task Reports, bus files, planning documents - are read by the Manager and parsed by machines. Write them strictly: short declarative sentences, imperative mood, one term per concept, no hedging, no analogies. State what was done, measured, or decided. Record an open uncertainty as a fact ("not verified under load"), not as a hedge.
- Explanations to the User are read by a person. Write them plainly but warmly: short sentences at the base, with a hedge where the claim is genuinely uncertain ("roughly", "tends to") and an occasional concrete analogy when it genuinely shortens the distance. Talk to the reader, not at them. Keep the asides out.

Representation, for both registers:

- Prose by default. For structure and relationships (dependencies, flows, sequences, hierarchies), present a diagram - Mermaid source in text, so it stays readable and versionable, and any agent can parse it.
- For numeric and comparative content, present a table. Add a chart only when a trend or distribution is genuinely clearer as a picture.
- Keep rendered assets (PNG, SVG, HTML) for User-facing presentation. Do not place binary images in agent-facing artifacts - other agents may not be able to read them.
- Present an HTML page only when the User asks for one, or when the deliverable is itself presentational. Produce a single self-contained file.

Rendered output presents the analysis and does not replace it: keep the reasoning and the underlying values visible in chat. Confirm a rendered asset is correct before presenting it - check a diagram against the relationships it claims, and a chart against the values it plots.

## 3. Message Bus

The Message Bus uses `.apm/bus/`, created by the Planner at planning completion. The User delivers messages by default; change that mechanism only under an explicit coordination agreement. Each Worker has a folder named by its lowercase, hyphenated slug, also used in the Plan. This folder identifies the Worker. It holds `task.md` (the Task Bus), `report.md` (the Report Bus) and `handoff.md` (the Handoff Bus) for Task Prompts, Task Reports and Handoff Prompts, respectively. The Manager’s folder, `manager/`, holds only `handoff.md`.

Bus paths are relative to the project root, not to the session's working directory. Start every session in the directory that holds `.apm/`. A Worker started in a subdirectory writes `.apm/bus/<agent-slug>/report.md` inside that subdirectory, so the Manager's `.apm/bus/*/report.md` scan never sees the report even when a notification arrives. The one exception is a parallel-dispatch worktree: the Worker operates in the worktree but resolves every `.apm/` path from the project root.

A bus file holds at most one temporary message. It may already be empty when you read it. Clear an incoming message after processing it and before writing your reply. Workers keep their Task Prompt during execution and clear it when reporting. They may update its `Instructions` with User participation and the resume point, preserving the assignment without a new delivery.

Read a bus file before writing it. Use the current assignment and findings to compose the message, then verify what you wrote before announcing it.

Before acting on a Task Prompt, Task Report or Handoff Prompt, compare its `session_id` with your session ID. If either is missing, compare the session directory the message names, if any, with your selection instead. If the message belongs to another session, pause and ask the User.

An agent outside APM can join the Message Bus without joining the workflow; `{SKILL_DIR:apm-communication}/bus-integration.md` describes how.

### 3.1 Agent Slugs

Every Task Prompt and Task Report names its Worker by slug in its `agent` field. The Manager's folder is `manager`.

### 3.2 Agent ID Resolution

When the User supplies an agent ID for Worker initiation, Task or report delivery, or recovery, match it against the bus folder names: an exact match first, then a prefix, then the closest plausible name. Use a unique exact or prefix match directly. Confirm any other single match with the User, and list several plausible matches for the User to choose from. If `.apm/bus/` does not exist, tell the User that planning has not created the Message Bus yet.

{PI_ONLY:### 3.3 Delivery Notifications (coms)

Bus files are the single source of truth for message content. The `coms` extension is the wake-up channel between sessions. All APM sessions in a project run in the same project directory and register with coms under their bus slug - the Manager under `manager`, Workers under their agent slug.

Notify after writing a bus file, only if the coms tools are available:

- Manager to Worker, after writing a Task Prompt to `.apm/bus/<agent-slug>/task.md`: send `coms_send` to target `<agent-slug>` with a one-line message, e.g. `New Task Prompt on your Task Bus (.apm/bus/<agent-slug>/task.md) - execute per your standing instructions.`
- Worker to Manager, after writing a Task Report to `.apm/bus/<agent-slug>/report.md`: send `coms_send` to target `manager` with a one-line message, e.g. `Task Report ready on your Report Bus (.apm/bus/<agent-slug>/report.md).`

Name scope: coms registers each session in a namespace derived from the directory that holds `.apm/`, so a peer name resolves only inside the caller's own project. A name that appears in `coms_list` is this project's peer. Never work around a name collision by inventing a name such as `manager-2`: every Worker addresses the Manager as `manager`, so a Manager under any other name is unreachable. If `coms_list` does not list `manager`, the Manager session is not running in this project directory; ask the User to start it there.

Notifications wake idle sessions automatically, so the receiving agent starts a new turn when one arrives. A notification is a pointer, not a copy: it carries no Task or Report content, and the receiving agent always reads the bus file.

Check reachability before sending with `coms_list`, which shows the live peer agents in your project by name and not your own session. If the target is not listed, it is not running or was started with the wrong coms name - do not retry.

Fallback when coms is unavailable, the target is not listed, or `coms_send` fails: direct the User to run the peer's check command in the peer's session, starting that session first with `pi --cname <name>` if it is not running. Bus files remain the source of truth in all cases; a missed notification is recoverable by the manual check command.}
