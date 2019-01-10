## Magicwand Project Plan

This page provides a three month, moving window project plan and is updated each week. It specifies which milestones are being worked on within the plan window and the current status. Milestones are listed in priority order (highest priority first).
* **Window:**  Jan/Feb/March 2019
* **Resources:** Alex Speasmaker (50%), Greg Pearson (25%), Jon Tourville (50%)
* **End Date:** April 2019

***

### Performance - Ring Buffer
Basic mwcomms/ins timing is pointing to a bottle neck in the request/response ring buffer. Need to drill down on this to figure out if the bottle neck really is in the ring buffer, is it on the request side or response side or both. We also need to think about possible solutions to prototype.
* **State:** In Progress
* **Priority:** High
* **Completion:** Performance is on par with vanilla apache stack
* [Tasks/Schedule/Status](https://github.com/twosixlabs/magicwand-commsbackbone/milestone/16)

***

### Mitigation - NPF
Get basic NPF filtering working on the INS along with one mitigation.
* **State:** In Progress
* **Priority:** High
* **Completion:** One or two NPF mitigations proven to work
* [Tasks/Schedule/Status](https://github.com/twosixlabs/magicwand-commsbackbone/milestone/15)

***

### Milestone: Bugs of the week
This milestone will be used to track non-blocking fixes we plan to work on.
* **State:** In Progress
* **Priority:** High (triage)
* **Completion:** Completion criteria and status tracked in individual issue
* [Tasks/Schedule/Status](https://github.com/twosixlabs/magicwand-commsbackbone/milestone/11)

***

### Enhancements
This Milestone is for lower priority enhancements, these will be worked if time permits.
* **State:** In Progress
* **Priority:** Low
* **Completion:** New features added to mwcomms/ins stack
* [Tasks/Schedule/Status](https://github.com/twosixlabs/magicwand-commsbackbone/milestone/17)

***

**Legend**
* **State:** Not Started | In Progress | Blocked (reason) | Completed
* **Priority:** High | Low

**Process**
* Any milestone listed on this page must have the "Due Date" set to the target completion date.

***