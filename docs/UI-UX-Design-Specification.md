> <b>Document status:</b> UI/UX design specification and Google Stitch prompt library. This is a design brief derived from the Nez product requirements. It distinguishes confirmed product constraints from proposed UI patterns. Screen layouts, labels, colors and prioritization are recommendations for prototyping, not implemented features or final technical decisions.

## 1. Purpose and source of truth

This page defines the proposed UI/UX scope for Nez: screen inventory, screen-level elements, suggested on-screen copy, copyright/attribution placement, Google Stitch prompts, reusable design system, interaction states and recommended design sequence.

The parent product specification remains the source of truth for product scope and architecture: <mention url="https://app.notion.com/p/438e73b9a6bc8176a4c6f14ab78d07b0">Nez</mention>.

Related technical references:

- <mention url="https://app.notion.com/p/438e73b9a6bc817b9405fa6330b2173f">Nez | Technology Stack & Dependencies</mention>
- <mention url="https://app.notion.com/p/438e73b9a6bc817fa4f0dba8a25ec144">Nez | Development Progress Log</mention>

<b>Important:</b> Nez is planned as a Windows-first, Android-second, cross-platform, local-first personal AI workspace. UI mockups must not imply that proposed features are already implemented. Use realistic prototype data and clearly distinguish simulated activity from verified system results.

## 2. Product and UX principles

### Product experience

Nez is one assistant with a central orchestrator, switchable working modes and reusable specialist workflows. It is not seven independent assistants or ten separate chatbots.

The experience should support:

- Text and voice conversations.
- Manual activation, push-to-talk and hands-free wake-word activation with "Hey Nez" and "Nez".
- Local model processing where supported.
- Optional cloud models, with explicit approval for every individual cloud request.
- Project-aware memory with visible scope and user controls.
- User-provided image analysis and explicitly captured screenshots.
- Controlled browser, file and supported desktop workflows.
- Specialist workflow delegation.
- Approval before sensitive or consequential actions.
- Verification before the assistant reports task completion.
- Useful supported mobile functionality when the Windows computer is offline.

### Seven proposed built-in modes

1. <b>General:</b> everyday assistance and mixed tasks.
2. <b>Design:</b> UX, UI, product design, research synthesis, information architecture, design systems and accessibility.
3. <b>Coding:</b> codebase exploration, implementation, debugging, tests and Git workflows.
4. <b>Research:</b> research planning, web search, evidence comparison, citations and reports.
5. <b>Creator:</b> content ideas, hooks, scripts, storyboards and creative workflows.
6. <b>Productivity:</b> documents, email, tasks, planning and supported integrations.
7. <b>Learning:</b> explanations, exercises, active recall and spaced repetition.

Modes are configurable working profiles. They may suggest tools and specialist workflows but cannot grant permissions or override global security policies.

### Core interaction: Automatic Mode Switching

Automatic Mode is the default. Nez identifies the user's task and activates the best-fit mode without requiring the user to choose one first.

<b>Mode selector behavior</b>

- Show an explicit selector with <b>Automatic</b>, General, Design, Creator, Coding, Research, Productivity and Learning.
- In Automatic, show the currently detected active mode and a subtle indication that it was selected automatically.
- When the task changes and another mode is selected, update the active-mode label without interrupting the conversation.
- When the user manually selects a mode, visibly indicate that the selection is manual and keep it until the user changes it or returns to Automatic.
- Provide a clear one-step way to return to Automatic.
- Preserve conversation history and active task state during a mode change.

<b>Suggested UI copy</b>

- Automatic setting: “Mode: Automatic”
- Automatically selected: “Design Mode · Automatic”
- Manually selected: “Coding Mode · Manual”
- Switch feedback: “Switched to Creator Mode for this task.”
- Ambiguous request: “I’m not sure which mode fits this task. Could you clarify?”
- Multi-discipline task: keep the primary mode visible; do not show rapid mode changes for supporting specialist workflows.

<b>UX constraints</b>

- Mode switching is not a permission change. Never imply that selecting a mode grants access to files, apps, microphone, screen capture or cloud services.
- Do not ask the user to approve every routine automatic mode change.
- Do not silently override a manual mode selection.
- Do not display a mode as active until the orchestrator has actually selected it.
- Keep the selector accessible in both the compact companion panel and full workspace.

### Ten proposed specialist workflows

Research, Design, Coding, Browser, File Management, Productivity, Creator, Learning, Vision and Voice.

The central orchestrator decides whether delegation is useful. Agents are reusable workflows, not independent always-running assistants. The global security gateway remains authoritative.

### Non-negotiable privacy and safety UX

- Local processing is the default.
- Every individual cloud AI request requires separate user approval.
- Consent must identify provider, model, reason and the data being transmitted.
- Sensitive actions require a separate approval step.
- Users must be able to inspect and revoke permissions.
- Screen capture is on demand, not continuous surveillance.
- Recording, speech processing, speaking, wake-word standby, microphone muted/off and privacy sleep must be distinguishable.
- Push-to-talk must remain available while wake-word listening is disabled.
- Microphone activity and task activity are separate states.
- The UI must never claim an action succeeded before the result is verified.
- Emergency stop must be accessible during active execution.

## 3. Screen inventory and priority

Priority definitions:

- <b>P0:</b> required for a first usable product experience or essential safety.
- <b>P1:</b> important core functionality after the first interaction loop.
- <b>P2:</b> additional functionality that can follow.

| # | Screen | Platform | Priority |
| --- | --- | --- | --- |
| 01 | Floating AI Orb | Windows | P0 |
| 02 | Compact Companion Panel | Windows | P0 |
| 03 | Welcome and Onboarding | Windows, Android | P0 |
| 04 | Initial Setup Wizard | Windows, Android | P0 |
| 05 | Main Dashboard | Windows, Android | P0 |
| 06 | Chat Workspace | Windows, Android | P0 |
| 07 | Live Task Execution | Windows, Android | P0 |
| 08 | Action Approval | Windows, Android | P0 |
| 09 | Cloud AI Consent | Windows, Android | P0 |
| 10 | Mode Manager | Windows, Android | P1 |
| 11 | Agent and Workflow Details | Windows, Android | P1 |
| 12 | Project Workspace | Windows, Android | P1 |
| 13 | Memory Manager | Windows, Android | P1 |
| 14 | Files and Knowledge | Windows, Android | P1 |
| 15 | Image and Screen Understanding | Windows, Android | P1 |
| 16 | Voice and Language Settings | Windows, Android | P1 |
| 17 | Model and AI Provider Settings | Windows, Android | P1 |
| 18 | Security and Permissions Center | Windows, Android | P0 |
| 19 | Activity and Audit History | Windows, Android | P1 |
| 20 | Integrations Manager | Windows, Android | P2 |
| 21 | Devices and Synchronization | Windows, Android | P1 — design target only; Android and pairing UI are not implemented |
| 22 | Notifications Center | Windows, Android | P1 |
| 23 | General and Appearance Settings | Windows, Android | P1 |
| 24 | Help, About and Legal | Windows, Android | P2 |

These are 24 design targets, not necessarily 24 separate routes. Dialogs, drawers, overlays and responsive variants may be components within a screen.

## 4. Detailed screen specifications and Stitch prompts

### 01. Floating AI Orb — P0

<b>Purpose:</b> The orb is Nez's recognizable desktop identity and primary entry point. It should feel alive, calm and premium without distracting from other work.

<b>UI elements</b>

- Transparent, frameless floating window.
- Original abstract 3D orb, translucent materials, organic particles and subtle internal illumination.
- State-based animation and restrained glow.
- Optional small status label and microphone indicator.
- Hover feedback, click, double-click, right-click and drag interactions.
- Remembered position, multi-monitor support and optional always-on-top.
- Context menu and clear hide-versus-quit behaviour.

<b>States to design:</b> Idle, Sleeping, Wake detected, Recording, Processing speech, Speaking response, Wake-word standby, Microphone muted/off, Privacy sleep, Permission denied, Microphone unavailable, Recognition error, Executing, Waiting for approval, Completed, Failed and Cancelled. Listening, speaking and task execution can overlap internally; show actual microphone and task state separately.

<b>Suggested copy</b>

- Idle: “I'm here.”
- Listening: “Listening…”
- Processing: “Thinking…”
- Responding: “Speaking…”
- Executing: “Working on your request…”
- Approval: “Your approval is needed.”
- Completed: “Task completed.”
- Failed: “Something went wrong.”
- Microphone off: “Microphone is off.”

<b>Copyright:</b> Do not put persistent copyright text on the orb. Keep “© 2026 Nez. All rights reserved.” in the companion context menu or About screen.

<b>Google Stitch prompt</b>

Design a premium floating AI assistant orb for a Windows desktop application called Nez. Create an original abstract 3D AI object made of translucent glass, fluid organic particles, subtle energy fields and soft internal illumination. It should feel intelligent, calm, futuristic and premium, not like a generic glowing ball. Create a transparent, frameless floating desktop window with the orb centered and ample transparent space around it. Design consistent visual states for Idle (slow organic movement), Sleeping (dimmed and almost motionless), Wake detected (short activation pulse), Listening (audio-reactive movement), Processing (circulating particles and inward movement), Speaking (outward sound-wave movement), Executing (controlled directional particle movement), Waiting for approval (distinct attention state), Completed (subtle success response), Failed (restrained warning) and Cancelled. Keep the orb consistent across states. Show a subtle microphone indicator and optional small status text. Conceptually support click, double-click, right-click and drag. Avoid unnecessary dashboard elements, labels and buttons. Make it an original, high-end AI companion.

### 02. Compact Companion Panel — P0

<b>Purpose:</b> Let users communicate without opening the full application.

<b>UI elements</b>

- Header with orb, Nez identity, mode selector, microphone status and expand control.
- Scrollable conversation area with user and assistant messages.
- Rich response content, code, links and attachment previews.
- Text composer, microphone, push-to-talk, file/image attachment and screenshot capture.
- Send, stop/cancel, new conversation and voice mute.
- Active task status and open-full-workspace action.

<b>Suggested copy</b>

- Greeting: “Hello. What would you like to work on?”
- Input: “Ask Nez anything…”
- Microphone tooltip: “Start voice interaction”
- Attachment tooltip: “Attach a file or image”
- Expand tooltip: “Open full workspace”
- Task status: “Searching the web…”

<b>Copyright:</b> “© 2026 Nez. All rights reserved.” in About/context menu, not in the conversation area.

<b>Google Stitch prompt</b>

Design a compact floating AI assistant panel for Nez, a premium Windows desktop personal AI assistant. Create a small rounded rectangular desktop panel with a refined surface and a subtle abstract AI orb in the header. Include a header with Nez logo, active mode selector, microphone status and expand button; scrollable conversation history with clear user/assistant differentiation; rich assistant responses supporting formatted text, code, links and attachments; contextual active-task status; and a bottom composer with text input, microphone, push-to-talk, attachment, screenshot capture and send controls. Include compact states for voice interaction, task execution and waiting for approval. Keep it small enough to float above other applications. Prioritize clear hierarchy, accessibility, functional density and restrained glass effects. It must feel like a practical professional desktop tool.

### 03. Welcome and Onboarding — P0

<b>Purpose:</b> Introduce the product and explain its local-first privacy approach.

<b>UI elements</b>

- Nez logo and hero orb illustration.
- Welcome heading and product description.
- Three feature highlights.
- Local-first privacy explanation.
- Get Started and restore-existing-setup actions.
- Language selector, Terms and Privacy links.

<b>Suggested copy</b>

- Heading: “Meet your personal AI workspace.”
- Description: “Think, create, research and get things done with one intelligent assistant.”
- Benefits: “One assistant. Multiple working modes.” / “Local-first intelligence and privacy.” / “Your tasks, tools and memory in one workspace.”
- Primary CTA: “Get started”
- Secondary: “Restore an existing setup”

<b>Copyright:</b> “© 2026 Nez. All rights reserved.”

<b>Google Stitch prompt</b>

Design the first-launch welcome screen for Nez, a premium local-first personal AI workspace. Target a 1440x900 Windows desktop. Create a sophisticated onboarding experience with an original abstract translucent AI orb illustration on one side and welcome content on the other. Heading: “Meet your personal AI workspace.” Description: “Think, create, research and get things done with one intelligent assistant.” Show three benefits: “One assistant. Multiple working modes.”, “Local-first intelligence and privacy.” and “Your tasks, tools and memory in one workspace.” Add “Get started” and “Restore an existing setup” actions, language selector, Terms of Service and Privacy Policy links. Use generous whitespace, clear typography and premium hierarchy. Make it welcoming and trustworthy, not overly futuristic. Do not assume account registration is required.

### 04. Initial Setup Wizard — P0

<b>Purpose:</b> Configure local runtime, model, voice and privacy settings.

<b>UI elements</b>

- Six-step progress indicator.
- Device compatibility check.
- Local runtime setup and status.
- Model selection/download and storage location.
- Microphone permission and wake-word configuration.
- Privacy and permission setup.
- Optional cloud provider configuration.
- Completion checklist.

<b>Steps:</b> Device check; Local AI runtime; Model configuration; Microphone and voice; Privacy and permissions; Finish setup.

<b>Suggested copy</b>

- Heading: “Let's set up Nez.”
- Description: “Configure your assistant to work securely on this device.”
- Local runtime: “Run AI locally whenever supported.”
- Microphone: “Allow microphone access for voice interaction.”
- Wake word: “Enable ‘Hey Nez’ detection.”
- Cloud: “Cloud AI is optional and requires your approval for every request.”
- Completion: “Your workspace is ready.”

<b>Copyright:</b> “© 2026 Nez. All rights reserved.”

<b>Google Stitch prompt</b>

Design a multi-step initial setup wizard for Nez on Windows desktop. Use a vertical progress stepper and central configuration workspace. Six steps: device compatibility, local AI runtime, AI model configuration, microphone and voice settings, privacy and permissions, setup completion. Include device capability information, runtime installation status, model selection cards, model download progress, storage path, microphone permission, wake-word toggle and optional cloud provider setup. Show statuses Not configured, Installing, Ready and Failed. Include Back, Continue and Skip optional setup actions. Privacy copy: “Cloud AI is optional. Every individual cloud request requires your approval.” Explain each step without overwhelming first-time users. Make it feel like a polished native desktop setup wizard, not a checkout flow.

### 05. Main Dashboard — P0

<b>Purpose:</b> Central home of Nez.

<b>UI elements</b>

- Persistent left navigation.
- New conversation and global search.
- Personalized greeting and main prompt composer.
- Mode shortcuts/selector.
- Recent conversations, active tasks and recent projects.
- Quick actions.
- Local/cloud runtime and device status.
- Notifications and settings access.

<b>Navigation:</b> Home, New conversation, Conversations, Projects, Tasks, Modes, Agents, Memory, Files & Knowledge, Activity, Integrations and Settings.

<b>Suggested copy</b>

- Heading: “Good morning. What are we working on?”
- Prompt: “Ask Nez to research, design, code or get something done…”
- Sections: “Continue where you left off”, “Active tasks”, “Your projects”, “Quick actions”.
- Local status: “Local AI ready”
- Cloud status: “Cloud AI requires approval”

<b>Copyright:</b> “© 2026 Nez. All rights reserved.” in a subtle sidebar utility area or About screen.

<b>Google Stitch prompt</b>

Design the main home dashboard of Nez, a premium local-first AI workspace. Target Windows desktop, 1440x900. Create a persistent left navigation sidebar, top utility bar and spacious central workspace. Sidebar: Home, New conversation, Conversations, Projects, Tasks, Modes, Agents, Memory, Files & Knowledge, Activity, Integrations and Settings. Main workspace: heading “Good morning. What are we working on?”, large AI prompt composer with text, microphone and attachment actions, mode selector, quick action cards for Research, Design, Coding, Creator and Learning, recent conversations, active task cards and recent projects. Top bar: global search, notification icon, device status and profile menu. Show local AI availability separately from cloud-consent status. Make it a professional productivity environment, not a generic analytics dashboard with irrelevant charts.

### 06. Chat Workspace — P0

<b>Purpose:</b> Primary text and multimodal interaction surface.

<b>UI elements</b>

- Conversation sidebar and title.
- Active mode indicator.
- User and assistant messages.
- Markdown, code blocks and copy actions.
- Citations, image/document previews and generated artifacts.
- Tool activity and specialist delegation indicators.
- Composer with voice, attachment and screenshot actions.
- Stop generation, regenerate, edit prompt and conversation menu.

<b>Suggested copy</b>

- Input: “Message Nez…”
- Empty state: “Start with a question, an idea or a task.”
- Tool status: “Nez is gathering information…”
- Agent status: “Research Specialist is working…”
- Disclaimer: “Nez can make mistakes. Verify important information.”

<b>Copyright:</b> Standard notice in the application shell; keep the AI disclaimer subtly visible near the composer.

<b>Google Stitch prompt</b>

Design the primary conversation workspace for Nez, Windows desktop 1440x900. Include a left conversation history sidebar, central conversation canvas, top header with title and active mode, clear user/assistant message presentation, rich Markdown, code blocks with language labels and copy actions, research citations, image and document previews, expandable specialist activity cards, tool execution progress and a bottom composer with text, microphone, push-to-talk, file attachment, screenshot capture and send controls. Include stop generation, regenerate, edit previous prompt and conversation actions. Show a realistic example conversation with a specialist activity card and cited research. Display “Nez can make mistakes. Verify important information.” Prioritize long-conversation readability, keyboard usability and a clean professional workspace. Avoid oversized chat bubbles and excessive gradients.

### 07. Live Task Execution — P0

<b>Purpose:</b> Show what Nez is doing during multi-step work.

<b>UI elements</b>

- Task title and overall status.
- Progress indicator and execution timeline.
- Current action, specialist and tool.
- Target application/browser.
- Optional permitted screenshot/preview.
- Elapsed time, pause, resume, cancel and emergency stop.
- Interruption/redirection input.
- Approval indicator and verified outcome.

<b>Suggested copy</b>

- Heading: “Working on your request”
- Example: “Find and organize relevant research.”
- Steps: Understanding request; Planning workflow; Opening browser; Searching; Comparing sources; Preparing results; Verifying completion.
- Actions: “Pause task”, “Cancel task”
- Input: “Tell Nez what to change…”
- Verified completion: “The result has been verified.”

<b>Copyright:</b> Standard application notice.

<b>Google Stitch prompt</b>

Design a live task execution screen for Nez, a controlled AI computer-use system. Target desktop 1440x900. Show task title and overall status, progress indicator, step-by-step execution timeline with completed/active/waiting/failed styles, current specialist, tool, target application or browser, optional live screenshot/activity preview, elapsed time, pause/resume/cancel controls, emergency stop and user interruption/redirection input. Example task: “Research three product design tools and prepare a comparison.” Example steps: understanding request, planning, opening browser, collecting sources, comparing results, preparing report and verifying output. Clearly distinguish running actions, actions waiting for permission and actions actually completed. Do not use a fake percentage as the only progress indicator. Emphasize transparency and user control.

### 08. Action Approval — P0

<b>Purpose:</b> Obtain explicit approval before sensitive or consequential actions.

<b>UI elements</b>

- Clear approval heading.
- Exact requested action and target.
- Reason, expected outcome and risk level.
- Permission scope.
- Expandable details.
- Approve once, Deny and Cancel task.

<b>Suggested copy</b>

- Heading: “Nez needs your approval.”
- Description: “Review this action before it continues.”
- Example: “Submit this form on your behalf?”
- Scope: “This approval applies only to this action.”
- Buttons: “Approve action”, “Deny”, “Cancel task”.

<b>Copyright:</b> Standard application notice.

<b>Google Stitch prompt</b>

Design a security-critical action approval interface for Nez, desktop and responsive mobile. It must not be confused with a normal assistant message. Show heading “Nez needs your approval.” Include exact action, target application/file/website, reason, expected outcome, risk classification, permission scope and expandable details. Example: “Submit this form on your behalf?” Buttons: “Approve action”, “Deny”, “Cancel task”. State that approval applies only to this action. Never use dark patterns, preselected consent, ambiguous labels or hidden consequences. Differentiate safe, sensitive and high-risk actions.

### 09. Cloud AI Consent — P0

<b>Purpose:</b> Obtain approval before each individual cloud model request.

<b>UI elements</b>

- Cloud processing indicator.
- Provider and model name.
- Reason for cloud processing.
- Exact data categories and selected attachments.
- Destination/provider information.
- One-request consent explanation.
- Approve, Continue locally and Cancel actions.

<b>Suggested copy</b>

- Heading: “This request requires cloud AI.”
- Description: “Nez can process this request using an external AI provider. Review what will be shared.”
- Provider example: “OpenAI”
- Model: “Selected cloud model”
- Data: “Your current prompt and selected attachments.”
- Consent: “Approval applies to this request only.”
- Buttons: “Approve this request”, “Continue locally”, “Cancel”.

<b>Copyright:</b> Standard application notice.

<b>Google Stitch prompt</b>

Design an explicit cloud AI consent screen for Nez. The product is local-first and cloud AI is disabled by default. Every individual cloud request requires separate user approval. Create a clear dialog with heading “This request requires cloud AI.” Explain why cloud processing is proposed. Show provider, specific model, information being transmitted, selected files/attachments and destination. State that approval applies to this request only. Actions: “Approve this request”, “Continue locally” and “Cancel”. Make transmitted data obvious; do not bury it in legal text or turn consent into a marketing upsell.

### 10. Mode Manager — P1

<b>Purpose:</b> Let users switch working profiles.

<b>UI elements</b>

- Seven mode cards with icon, name, description and active state.
- Preferred workflows, knowledge scope and suggested tools.
- Activate, edit and create custom mode actions.
- Mode details and auto-detection suggestion preference.

<b>Suggested copy</b>

- Heading: “Choose how Nez works.”
- Description: “One assistant, different working approaches.”
- CTA: “Activate mode”
- Preference: “Suggest a mode when relevant.”
- Custom: “Create custom mode”

<b>Copyright:</b> Standard application notice.

<b>Google Stitch prompt</b>

Design the Mode Manager for Nez. Show seven consistent mode cards: General, Design, Coding, Research, Creator, Productivity and Learning. Each card includes icon, name, short description, active/inactive state, preferred specialist workflows, relevant knowledge scopes, activate button and more options. Add a selected-mode detail panel with behavioural instructions, preferred tools and associated agents. Include create-custom-mode and automatic-mode-suggestion settings. Clearly communicate that modes are profiles of one assistant, not independent assistants.

### 11. Agent and Workflow Details — P1

<b>Purpose:</b> Explain specialist workflows and their activity.

<b>UI elements</b>

- Directory of ten specialist workflows.
- Name, description, capability tags and tools.
- Current activity state and assigned task.
- Input/output summaries.
- Workflow timeline, result, error and retry information.

<b>Suggested copy</b>

- Heading: “Specialist workflows”
- Description: “Nez delegates specialized work when it improves the result.”
- Example: “Research Specialist”
- Status: “Waiting for task”
- Running: “Processing assigned task…”
- Completion: “Workflow completed and returned its result.”

<b>Copyright:</b> Standard application notice.

<b>Google Stitch prompt</b>

Design an Agent and Workflow management screen for Nez. Show specialist workflows as reusable capabilities controlled by one central orchestrator: Research, Design, Coding, Browser, File Management, Productivity, Creator, Learning, Vision and Voice. Each entry includes name, description, capability tags, tools and activity state. Selected detail panel shows workflow templates, execution history, input/output summaries and error/retry information. Show a timeline of delegation and return to the central orchestrator. Do not depict ten separate chatbots or always-running agents. Show shared security and permission controls.

### 12. Project Workspace — P1

<b>Purpose:</b> Organize conversations, memory, documents and tasks by project.

<b>UI elements</b>

- Project list/search and create action.
- Project name, description and instructions.
- Overview, conversations, tasks, files, knowledge and scoped memory.
- Recent activity and project settings.
- Archive/delete controls.

<b>Suggested copy</b>

- Heading: “Your projects”
- Description: “Keep conversations, tasks and knowledge organized.”
- CTA: “Create project”
- Empty state: “Start a project to bring related work together.”
- Detail: “Everything related to this project, in one place.”

<b>Copyright:</b> Standard application notice.

<b>Google Stitch prompt</b>

Design a Project Workspace for Nez. Create a desktop interface organizing AI conversations, tasks, files and scoped memory. Include project list/search, create project, name/description, project-specific instructions, overview, recent conversations, active tasks, files and knowledge, project memory, activity history and archive/settings. Selected project has tabs: Overview, Conversations, Tasks, Files, Knowledge and Memory. Make it an intelligent personal workspace, not a conventional enterprise project-management tool.

### 13. Memory Manager — P1

<b>Purpose:</b> Make assistant memory visible and user-controlled.

<b>UI elements</b>

- Global, project, mode, conversation, task and knowledge memory categories.
- Search/filter and memory entries.
- Content, scope, source and created/updated date.
- Detail/usage explanation.
- Edit, delete and retention controls.

<b>Suggested copy</b>

- Heading: “What Nez remembers.”
- Description: “Manage the information used to personalize your assistant.”
- Categories: “Global”, “Projects”, “Modes”, “Conversations”, “Tasks”.
- Actions: “Edit memory”, “Delete memory”.
- Empty state: “No saved memories in this category.”

<b>Copyright:</b> Standard application notice.

<b>Google Stitch prompt</b>

Design a privacy-first Memory Manager for Nez. Let users inspect and manage Global preferences, Project memory, Mode memory, Conversation history, Task/workflow history and Knowledge/procedural memory. Each entry shows content, category/scope, source, created or updated date, edit and delete actions. Include search, filters, retention controls and a detail panel explaining where a memory is used. Prioritize transparency and user control. Do not present memory as invisible or mysterious.

### 14. Files and Knowledge — P1

<b>Purpose:</b> Provide controlled access to documents and project knowledge.

<b>UI elements</b>

- Folder navigation, file listing and search.
- Recent files, upload/import and preview.
- Metadata, access scope and indexing status.
- Processing errors.
- Move/delete controls and document generation.

<b>Suggested copy</b>

- Heading: “Files and knowledge”
- Description: “Bring your documents into Nez and use them as context for your work.”
- CTA: “Add files”
- Statuses: “Ready to use”, “Indexing…”
- Error: “This file could not be processed.”
- Scope: “Available to this project only.”

<b>Copyright:</b> Standard application notice.

<b>Google Stitch prompt</b>

Design a Files and Knowledge workspace for Nez. Include left folder navigation, main file listing, search, recent files, file type icons and metadata, upload/import, document preview, processing/indexing status, project/global knowledge scope selector, access controls, move and delete. Show states Uploading, Reading, Indexing, Ready and Failed. Include an option to ask Nez questions about the selected file. Make permissions and knowledge scope clear; adding a document must not imply unrestricted access to every project.

### 15. Image and Screen Understanding — P1

<b>Purpose:</b> Understand user-provided images and explicitly captured screenshots.

<b>UI elements</b>

- Upload image and screenshot capture.
- Screen/window target selection.
- Preview, crop and region selection.
- Analysis prompt.
- Local/cloud processing indicator.
- Results, follow-up input and delete attachment.
- Permission indicator.

<b>Suggested copy</b>

- Heading: “Let Nez see what you're working on.”
- Description: “Upload an image or capture a screen when you need visual assistance.”
- Actions: “Capture screen”, “Upload image”
- Status: “Ready to analyse”
- Privacy: “Screen capture is on demand. Nez does not continuously monitor your screen.”

<b>Copyright:</b> Standard application notice.

<b>Google Stitch prompt</b>

Design an image and screenshot understanding workspace for Nez. Include upload image, explicit screenshot capture, screen/window selection, image preview, optional crop/region selection, analysis prompt, Local or Cloud processing indicator, result panel, follow-up input and delete/clear controls. Show the notice “Screen capture is on demand. Nez does not continuously monitor your screen.” Include a realistic analysis example. Emphasize user control over what is captured and analysed.

### 16. Voice and Language Settings — P1

<b>Purpose:</b> Configure voice interaction and supported languages.

<b>UI elements</b>

- Microphone permission and wake listening toggle.
- Input/output device selection.
- Wake phrases “Hey Nez” and “Nez”.
- Both wake phrases enabled together by default where engine support permits.
- Sensitivity and microphone test.
- Separate active-session timeout and extended inactivity/privacy-sleep timeout controls.
- Immediate stop-listening and microphone-mute controls.
- Speech recognition and TTS engine.
- Automatic response language for Hindi (Devanagari or Roman), English and Hinglish/mixed-language text.
- Optional manual response-language override as a future setting.
- Voice selection, speed and volume.
- Live captions, push-to-talk, manual activation and interruption.

Automatic text-language behavior is a confirmed requirement. Voice recognition and speech output remain separate planned capabilities; this settings mockup must not imply multilingual voice is implemented.

<b>Suggested copy</b>

- Heading: “Voice and language”
- Description: “Make Nez comfortable to talk to.”
- Wake phrase: “Hey Nez”
- Status: “Wake-word standby — listening locally”
- Privacy: “Wake-word standby uses a local detector. It is not active conversation, and no raw audio is sent to the cloud.”
- Sleep: “Privacy sleep — microphone off”
- Toggle: “Show live captions”
- Test: “Test your microphone”

<b>Copyright:</b> Standard application notice.

<b>Google Stitch prompt</b>

Design a complete Voice and Language Settings screen for Nez. Group settings into Microphone and privacy (permission, wake listening, input device, test), Wake word (“Hey Nez”, “Nez”, sensitivity), Speech recognition (engine, Hindi/English/Hinglish), Voice output (TTS engine, voice, speed, volume, test) and Interaction (push-to-talk, manual activation, live captions, interruption). Explain that wake-word detection uses local audio processing and full speech capture begins only after activation. Use practical grouped settings, not oversized decorative cards.

### 17. Model and AI Provider Settings — P1

<b>Purpose:</b> Configure local models and optional cloud providers.

<b>UI elements</b>

- Local model list, model purpose, size and resource requirements.
- Installed/download status and progress.
- Default reasoning, vision and embedding models.
- Cloud provider connection and model selection.
- Credential status, enable/disable and test actions.
- Hardware availability and provider priority.

<b>Suggested copy</b>

- Heading: “AI models and providers”
- Description: “Choose how Nez processes your requests.”
- Sections: “Local processing”, “External AI providers”
- Statuses: “Installed”, “Downloading”, “Unavailable”
- Notice: “Every cloud request requires individual approval.”
- CTA: “Test model”

<b>Copyright:</b> Standard application notice.

<b>Google Stitch prompt</b>

Design the AI Model and Provider Settings screen for Nez. Create Local Models and Cloud Providers sections. Local model cards show name, purpose (reasoning, vision, embeddings), installed/download status, size, hardware requirements, default selection and test action. Cloud provider cards show provider, connection status, model selection, credential status, enable/disable and test connection. Include CPU, RAM and GPU memory availability where useful. Prominently state “Every cloud request requires individual approval.” Differentiate installed, available, downloading and recommended models; do not imply a proposed model is installed.

### 18. Security and Permissions Center — P0

<b>Purpose:</b> Central location for permission and security controls.

<b>UI elements</b>

- Overall security status.
- Microphone, screen capture, local files, browser, desktop automation and integration permissions.
- Cloud consent and sensitive-action rules.
- Device trust, credential protection and permission history.
- Review/revoke controls and emergency stop.

<b>Suggested copy</b>

- Heading: “Your privacy. Your control.”
- Description: “Control what Nez can access and which actions require your approval.”
- Status: “Protected”
- CTA: “Review permissions”
- Emergency action: “Stop all active tasks”
- Notice: “Modes and agents cannot override your permissions.”

<b>Copyright:</b> Standard application notice.

<b>Google Stitch prompt</b>

Design the central Security and Permissions Center for Nez. This is a critical product screen. Include overall security status, microphone, screen capture, local file, browser automation, desktop automation, external integration, cloud AI consent, sensitive action approval policies, device trust, credential storage and permission history. Include a clear emergency control “Stop all active tasks”. Display “Modes and agents cannot override your permissions.” Each permission shows current state, scope and review/revoke controls. Avoid meaningless security scores or claims of perfect security. Focus on actual access controls and transparency.

### 19. Activity and Audit History — P1

<b>Purpose:</b> Show what Nez did, when and what was verified.

<b>UI elements</b>

- Searchable timeline.
- Task name and triggering request.
- Mode and specialist workflow.
- Tools invoked.
- Approval and cloud-request events.
- Outcome, timestamps, errors and cancellations.
- Filters and event detail.
- Export audit records.

<b>Suggested copy</b>

- Heading: “Activity history”
- Description: “See what Nez did, when it happened and what was verified.”
- Filters: “All activity”, “Approvals”, “Cloud requests”, “Failed tasks”
- Empty state: “No activity recorded yet.”

<b>Copyright:</b> Standard application notice.

<b>Google Stitch prompt</b>

Design an Activity and Audit History screen for Nez. Create a searchable timeline with date/time, task name, triggering request, active mode, specialist workflow, tools invoked, permission/approval events, cloud provider requests, execution outcomes, verified results, errors and cancellations. Filters: All Activity, Approvals, Cloud Requests, Completed Tasks, Failed Tasks and Cancelled Tasks. Selecting an event opens a detailed sequence of actions and results. Keep records factual and privacy-conscious. Never display credentials, API keys or unnecessary private content.

### 20. Integrations Manager — P2

<b>Purpose:</b> Connect external services with explicit scopes.

<b>UI elements</b>

- Integration directory, connected/available filters and search.
- Service logo/name/description.
- Connect/disconnect and manage-access actions.
- Granted permissions, data scopes and last sync.

<b>Potential services:</b> Gmail, Google Calendar, Notion, GitHub, Figma and Microsoft applications. Availability depends on implementation and supported integrations.

<b>Suggested copy</b>

- Heading: “Connect your tools.”
- Description: “Bring the services you use into your Nez workspace.”
- Actions: “Connect”, “Manage access”
- Status: “Connected”
- Notice: “You can revoke an integration at any time.”

<b>Copyright:</b> Standard application notice.

<b>Google Stitch prompt</b>

Design an Integrations Manager for Nez. Create a directory with service cards for Gmail, Google Calendar, Notion, GitHub, Figma and Microsoft applications. Each card includes logo, name, short description, connection status, Connect/Disconnect, granted permissions, last synchronization and Manage access. Include search and Connected/Available filters. Show exactly what capabilities and data scopes are available. Do not imply that connecting a service grants unlimited access.

### 21. Devices and Universal Access — P1

<b>Purpose:</b> Manage multiple devices and connectivity.

<b>UI elements</b>

- Current and registered devices.
- Device name/type, online/offline, last seen and sync status.
- Pending sync items and local/offline status.
- Pairing state, device identity and advertised capabilities.
- Available operations and permission scopes for each device.
- Local-network connection or authenticated remote-relay status.
- Remote execution availability, task progress and cancellation.
- Gallery and file search, image/video previews, multi-selection and transfer progress.
- Device permissions, revoke/remove action and transfer verification result.
- Local/offline functionality and retry status.

<b>Suggested copy</b>

- Heading: “Your connected devices”
- Description: “Find and use permitted capabilities on your connected devices.”
- Statuses: “Online”, “Offline”, “Local connection”, “Relay connection”, “Transferring”
- Notice: “Your mobile assistant can continue with supported local features while your computer is offline.”

<b>Copyright:</b> Standard application notice.

<b>Google Stitch prompt</b>

Design a Devices and Universal Access screen for Nez. Show paired Windows and Android devices first, with later macOS/iOS placeholders. Include device identity, capabilities, permissions, availability and task status. Show that direct encrypted Wi-Fi/LAN is preferred on a shared network and an authenticated outbound relay is used across networks; do not imply router port forwarding or direct public exposure. Bluetooth may assist discovery/pairing but is not the file-transfer path. Include a gallery workflow with Android image search, metadata and thumbnails, preview, multi-selection, choosing a Windows destination, encrypted transfer progress, integrity verification, cancellation and explicit partial/failure states. Clearly distinguish local/offline functionality from operations requiring a reachable device. A device agent exposes only platform-supported, user-permitted capabilities; do not imply unrestricted application or operating-system control.

### 22. Notifications Center — P1

<b>Purpose:</b> Surface important events without distracting users.

<b>UI elements</b>

- Notification list and unread state.
- Task completion, approval required, task failure, device offline, sync issue, model download and integration events.
- Timestamp and action.
- Mark as read, clear and preference controls.

<b>Suggested copy</b>

- Heading: “Notifications”
- Empty state: “You're all caught up.”
- Examples: “Nez completed your research task.” / “Approval required to continue.” / “Your Windows device is offline.”

<b>Copyright:</b> Standard application notice in the parent application.

<b>Google Stitch prompt</b>

Design a Notifications Center for Nez. Create a clean inbox with Task updates, Approval requests, Task failures, Device connectivity, Synchronization, Model downloads and Integrations. Each item has icon, concise title, short description, timestamp and relevant action. Include unread indicators, mark as read, clear all and preference controls. Give security approvals and failures more prominence than ordinary completion messages. Empty state: “You're all caught up.”

### 23. General and Appearance Settings — P1

<b>Purpose:</b> Manage application-wide preferences.

<b>UI elements</b>

- Settings navigation.
- General, appearance, theme, accent color, typography, font size and layout density.
- Startup behaviour and floating companion preferences.
- Always-on-top and position persistence.
- Notifications, keyboard shortcuts, language, accessibility and data/backup settings.
- Restore defaults.

<b>Suggested copy</b>

- Heading: “Settings”
- Description: “Make Nez work the way you prefer.”
- Sections: “Appearance”, “Application behaviour”, “Floating companion”, “Accessibility”
- Action: “Restore defaults”

<b>Copyright:</b> Standard application notice.

<b>Google Stitch prompt</b>

Design the General and Appearance Settings screen for Nez. Create a settings workspace with secondary navigation. Include General, Appearance, Theme, Accent color, Typography and font size, Layout density, Startup behaviour, Floating companion, Always-on-top, Position persistence, Notifications, Keyboard shortcuts, Accessibility, Application language and Data/backups. Use grouped controls, toggles, dropdowns and helper text. Include dark and light theme previews. Keep settings consistent and accessible; avoid oversized cards for every option.

### 24. Help, About and Legal — P2

<b>Purpose:</b> Explain the product and provide support/legal information.

<b>UI elements</b>

- Logo, product name, version/build information and description.
- Documentation, help and troubleshooting.
- Privacy Policy, Terms of Service, open-source licenses and third-party notices.
- AI limitations, diagnostics export and feedback.

<b>Suggested copy</b>

- Heading: “About Nez”
- Tagline: “Your personal AI workspace.”
- Description: “A local-first assistant designed to help you think, create and get things done.”
- Links: “Documentation”, “Privacy Policy”, “Terms of Service”, “Open-source licenses”
- Footer: “© 2026 Nez. All rights reserved.”

<b>Google Stitch prompt</b>

Design the Help, About and Legal screen for Nez. Include Nez logo and product name, tagline “Your personal AI workspace.”, version/build information, short description, Documentation, Help and troubleshooting, Privacy Policy, Terms of Service, Open-source licenses, Third-party notices, AI limitations, feedback and diagnostics export. Include “© 2026 Nez. All rights reserved.” Use a simple readable layout with clear link hierarchy, not promotional sections.

## 5. Additional states and reusable overlays

These are required design states, not necessarily separate routes.

| Component/state | Required design |
| --- | --- |
| Empty states | No conversations, projects, tasks or memories |
| Loading | Model loading, response generation and file processing |
| Error | Network, model, provider and tool errors |
| Voice states | Recording, processing speech, speaking response, wake-word standby, muted/off, privacy sleep, permission denied, microphone unavailable and recognition error |
| Offline | No internet, disconnected device and local-only operation |
| Permission denied | Microphone, file, browser and screen permissions |
| Model unavailable | Model not installed or insufficient resources |
| Task interruption | Paused, redirected and cancelled |
| Task recovery | Resume or safely restart |
| Approval expired | Timed out or rejected approval |
| Cloud unavailable | Continue locally or retry |
| Sync conflict | Resolve conflicting device changes |
| Confirmation | Delete, overwrite, move or disconnect |
| Update | Update available and installation status |
| Accessibility | Keyboard focus, high contrast and screen reader states |

### Floating orb context menu

Design this as a reusable component:

- Open Nez
- New conversation
- Start voice
- Computer control
- Mute voice
- Keep on top
- Move to edge
- Settings
- Hide companion
- Quit Nez

When a task is active, conditionally show Pause task and Stop task.

<b>Critical distinction:</b> Hide must not terminate the runtime or discard an active task. Quit must be an explicit application shutdown action.

## 6. Shared design system

### Recommended visual direction

Working direction: <b>“Intelligence, in a calmer form.”</b> Combine organic intelligence, translucent materials and functional productivity design.

Suggested palette (proposed, not a locked brand standard):

| Token | Suggested value | Usage |
| --- | --- | --- |
| Obsidian | #101216 | Main background |
| Surface | #191D24 | Main panels |
| Elevated | #272D37 | Elevated surfaces |
| Aqua | #78D9D0 | Primary accent |
| Violet | #8D8AFB | Secondary accent |
| Text | #E8EDF2 | Primary text |
| Muted | #9BA5B2 | Secondary text |
| Warning | #E9B96E | Warning state |

Typography:

- Inter or Manrope for application UI.
- JetBrains Mono for code.

Component characteristics:

- 10–16 px corner radii for common application components.
- Subtle borders rather than excessive shadows.
- Generous spacing and clear active/inactive states.
- Minimal gradients.
- Glassmorphism primarily for the orb and floating companion.
- Consistent iconography and accessible contrast.

<b>Design recommendation:</b> Keep the main application predominantly solid and readable. Make the floating companion visually distinctive and translucent. Do not make every screen glassmorphic; excessive transparency harms contrast and readability.

### Reusable components

| Component | Reuse locations |
| --- | --- |
| App sidebar | All main application screens |
| Top navigation | Main application |
| Orb component | Companion and voice experiences |
| Message component | Chat and compact panel |
| Input composer | Chat and companion |
| Mode selector | Dashboard and chat |
| Task status card | Dashboard and task screens |
| Workflow timeline | Task and agent screens |
| Approval dialog | Security and execution |
| Cloud consent dialog | Model processing |
| Permission card | Security and settings |
| Memory card | Memory manager |
| File card | Files and projects |
| Device card | Device manager |
| Notification item | Notifications |
| Settings group | All settings |
| Empty state | Across the application |
| Confirmation dialog | Destructive actions |

## 7. Shared Google Stitch master design brief

Use this as the design context before generating individual screens. Then paste the screen-specific prompt from Section 4.

<b>Master prompt</b>

Nez is a premium cross-platform, local-first personal AI workspace. It combines conversational AI, voice interaction, specialist workflows, personal memory, research, coding assistance, file management, visual understanding and controlled computer interaction. Windows is the first target, Android second; macOS and iOS are future platforms.

Design philosophy: calm, focused, transparent, trustworthy and refined. Combine organic intelligence, translucent materials, minimal futuristic aesthetics and professional productivity. The abstract AI orb is Nez's signature visual identity.

Visual direction: dark-first interface, deep charcoal backgrounds, layered surfaces, subtle aqua and violet accents, restrained gradients, refined typography, soft borders, consistent radii and accessible contrast. Use Inter or Manrope for UI and JetBrains Mono for code. Do not overuse glassmorphism; reserve stronger transparency and fluid effects for the floating companion.

Desktop target: 1440x900, persistent left navigation, top utility bar, spacious central workspace and contextual right panels where useful.

Mobile target: approximately 393x852, bottom navigation, full-screen conversation, mobile-friendly action sheets, native-feeling permission dialogs, clear task progress and touch-friendly controls.

Core navigation: Home, Conversations, Projects, Tasks, Modes, Agents, Memory, Files & Knowledge, Activity, Integrations and Settings.

Modes: General, Design, Coding, Research, Creator, Productivity and Learning.

Product interactions: text, voice, wake-word, microphone privacy control, image/screenshot understanding, live task execution, specialist activity, user approvals, cloud consent, local memory, file management and device synchronization.

Privacy: local-first by default. Every individual cloud AI request requires explicit approval. Sensitive actions require separate approval. The interface must show real system states and verified outcomes. Never imply completion before verification.

Orb states: Idle, Sleeping, Wake Detected, Listening, Processing, Responding, Executing, Waiting for Approval, Completed, Failed and Cancelled.

Quality requirements: consistent design tokens and reusable components, accessible contrast, consistent spacing, clear feedback, proper loading/empty/error/offline states, realistic content and consistent navigation. No unnecessary charts, decorative statistics or inconsistent screen styles.

## 8. Recommended Google Stitch workflow

Do not generate 24 unrelated screens randomly. Establish the design language and shared shell first.

1. <b>Visual identity:</b> Floating orb, orb states, compact companion, design system and main application shell.
2. <b>Core interaction:</b> Welcome/onboarding, setup wizard, dashboard, chat and live task execution.
3. <b>Security and trust:</b> Action approval, cloud consent, security center and permission management.
4. <b>Intelligence management:</b> Modes, agents, projects, memory, files and vision.
5. <b>Configuration:</b> Voice/language, model providers, integrations, devices, notifications, settings, activity and About.
6. <b>Android adaptation:</b> Reuse the visual identity and component language, but redesign around mobile interactions. Do not simply shrink desktop layouts.

### Stitch quality checklist

Before accepting a generated screen, check:

- Does it use the shared navigation and design tokens?
- Is the information hierarchy clear at the target viewport?
- Are primary and secondary actions distinguishable?
- Are loading, empty, error and offline states considered?
- Are local and cloud processing states distinguishable?
- Are microphone state and task state separate?
- Are approvals explicit and scoped?
- Is the screen usable without relying on color alone?
- Does the layout work at realistic content lengths?
- Does it look like Nez rather than an unrelated template?

## 9. Copyright, attribution and legal copy

### Standard copyright notice

“© 2026 Nez. All rights reserved.”

Use in the application shell/About screen, not as a persistent overlay on the orb or inside every conversation. Individual screens may rely on the shared application shell.

### Privacy notice

“Your data stays on your device by default. External AI processing requires your explicit approval.”

### AI disclaimer

“AI-generated responses may contain errors. Review important information before relying on it.”

### Third-party notice

“Nez may connect to third-party services. Their respective terms and privacy policies apply.”

### About description

“Nez is a personal AI workspace designed to help you think, create, learn and get things done.”

<b>Legal implementation note:</b> A copyright line alone does not establish ownership of third-party assets, fonts, models or dependencies. Before release, confirm the legal entity that owns Nez and include appropriate third-party license and attribution notices. The year and wording should be reviewed at release.

## 10. What is documented as built versus planned

This table separates implemented desktop behaviour from product requirements that remain planned. Proposed screens and prototype states must not imply that unimplemented capabilities are already working. See [Development-Progress-Log.md](Development-Progress-Log.md) for the canonical status and verification results.

| Component | Documented status |
| --- | --- |
| Workspace | Confirmed at `D:\code\nezai` |
| Python backend | Configuration, logging, orchestration, mock/Ollama providers, FastAPI health/chat endpoints and the automated device/registry/pairing foundation are implemented |
| Python verification | <code>tests/devices/test_pairing.py</code>: 15 passed; <code>tests/devices</code>: 54 passed; full Python suite: 111 passed, 1 warning |
| Local model | Ollama configured with `qwen3.5:2b`; real local responses verified |
| Flutter Windows application | Implemented; communicates with local API and automatically starts the backend when needed |
| Backend process ownership | Windows Job Object manages the backend started by the client; Debug and Release startup/shutdown were tested at the prior checkpoint |
| Orb and companion panel | Native Windows orb/panel expansion animation was visually tested; palette changes were applied and accepted |
| Chat interface | Header, connection status, message area and input composer implemented; real AI responses appear in chat |
| Current UI verification | Eight staged Flutter/C++ files changed after the prior checkpoint; fresh visual/layout, formatting, analyzer, tests and build checks are needed |
| Flutter validation | Earlier checkpoint: formatting succeeded and 12 Flutter tests passed. Analyzer output had Material import deprecation notices; a follow-up import change has not been re-analyzed |
| Windows build | Earlier Release build succeeded; current staged UI changes need a fresh build |
| Voice interaction | Not implemented: push-to-talk, wake-word activation, ASR, TTS, voice commands and three-state microphone lifecycle are planned |
| Universal Device Access | Confirmed requirement, not implemented; Android is not implemented, and the first milestone is to build Android support and enable paired Windows-to-Android image access and transfer |
| Automatic multilingual text behavior | Confirmed requirement, not implemented or evaluated; multilingual voice is not implemented and follows the finalized Windows voice milestones |
| Conversation persistence, permissions and safety workflows | Planned; not represented as implemented by design mockups |
| Android client | Not implemented; enable Android support in the existing Flutter project before building the first usable Android application |

Open decisions include final model choices, wake-word engine, cloud providers and permission matrix. Hybrid local-network/remote-relay connectivity is confirmed as a product decision; the discovery, transport, relay and cryptographic implementation candidates still require validation. UI prototypes may simulate states, but simulated states must not be mistaken for functioning backends.

## 11. Recommended first design milestone

Start with the <b>Nez Companion Experience</b>:

1. Orb visual identity.
2. Ten orb states.
3. Orb animation behaviour.
4. Compact interaction panel.
5. Context menu.
6. Transition into the full application.
7. Windows desktop positioning and interaction.

The orb should have an original visual identity rather than copying ChatGPT voice UI, Siri or another assistant.

As a design prerequisite for voice implementation, prototype Recording, Processing speech, Speaking response, Wake-word standby, Microphone muted/off and Privacy sleep separately from task execution states. The prototype must not imply that wake-word listening works or that privacy sleep can still detect a wake phrase.

## 12. Open questions to resolve during design validation

These are not settled by this UI specification:

- Final brand palette, logo and typography.
- Exact orb geometry, animation language and implementation constraints.
- Final navigation labels and whether any destinations should be grouped.
- Which P1/P2 features are included in the first public release.
- Exact Android navigation and background-execution constraints.
- Final copy/legal wording and owning legal entity.
- Which model/provider and integration options are actually available at launch.
- Which task actions require approval and the final risk taxonomy.

Resolve these through product decisions and technical validation. Do not silently convert a visual proposal into a confirmed product requirement.